-- Persistent seller/collector login (90-day sliding sessions) + dual-role
-- accounts: one email/mobile may hold BOTH a seller and a collector profile.
-- Admin sessions stay short-lived and are never persisted by the website.

-- 1) Sessions: seller/collector 90 days sliding, admin 12 hours
alter table public.app_sessions
  alter column expires_at set default now() + interval '90 days';

create or replace function public._new_session(p_profile uuid, p_role text)
returns text language plpgsql security definer set search_path=public, extensions as $$
declare v_token text;
begin
  v_token := encode(gen_random_bytes(24),'hex');
  insert into app_sessions(profile_id, role, token_hash, expires_at)
  values (p_profile, p_role, encode(digest(v_token,'sha256'),'hex'),
          now() + case when p_role = 'admin' then interval '12 hours'
                       else interval '90 days' end);
  return v_token;
end $$;

create or replace function public._check_session(p_token text, p_role text)
returns uuid language plpgsql security definer set search_path=public, extensions as $$
declare v_profile uuid; v_expires timestamptz;
begin
  select profile_id, expires_at into v_profile, v_expires from app_sessions
  where token_hash = encode(digest(p_token,'sha256'),'hex')
    and role = p_role and expires_at > now();
  if not found then raise exception 'Session expired, login again'; end if;
  -- Sliding renewal for seller/collector: active users stay logged in.
  -- Only write once the session is more than ~10 days old to avoid
  -- an UPDATE on every polling call.
  if p_role in ('seller','collector') and v_expires < now() + interval '80 days' then
    update app_sessions set expires_at = now() + interval '90 days'
    where token_hash = encode(digest(p_token,'sha256'),'hex') and role = p_role;
  end if;
  return v_profile;
end $$;

-- Extend existing seller/collector logins so nobody is logged out by this change
update public.app_sessions set expires_at = now() + interval '90 days'
where role in ('seller','collector') and expires_at > now();

create or replace function public.logout_session(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
begin
  delete from app_sessions
  where token_hash = encode(digest(p_token,'sha256'),'hex');
  return jsonb_build_object('logged_out', true);
end $$;
revoke all on function public.logout_session(text) from public;
grant execute on function public.logout_session(text) to anon, authenticated;
revoke all on function public._new_session(uuid,text) from public, anon, authenticated;
revoke all on function public._check_session(text,text) from public, anon, authenticated;

-- 2) Dual role: mobile/email unique per role, not globally.
--    Same person can be seller AND collector with same email + mobile.
alter table public.profiles drop constraint if exists profiles_mobile_key;
create unique index if not exists profiles_role_mobile_key
  on public.profiles(role, mobile);
create unique index if not exists profiles_role_email_key
  on public.profiles(role, lower(email)) where email is not null and email <> '';

-- Admin creating a collector must never overwrite that person's seller profile
create or replace function public.admin_create_collector2(p_token text,p_name text,p_mobile text,p_email text,p_pin text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_id uuid; v_email text := lower(trim(p_email));
begin
  perform _check_session(p_token,'admin');
  select id into v_id from profiles
  where role='collector' and (mobile=p_mobile or lower(email)=v_email)
  order by created_at limit 1;
  if v_id is null then
    insert into profiles(customer_id,role,name,mobile,email,collector_status,pin_hash)
    values ('KWC'||upper(substr(md5(random()::text || clock_timestamp()::text),1,6)),
            'collector',trim(p_name),p_mobile,v_email,'approved',crypt(p_pin,gen_salt('bf')))
    returning id into v_id;
  else
    update profiles set name=trim(p_name), mobile=p_mobile, email=v_email,
      collector_status='approved', pin_hash=crypt(p_pin,gen_salt('bf'))
    where id=v_id;
  end if;
  return jsonb_build_object('id',v_id,'name',p_name,'mobile',p_mobile,'email',v_email);
end $$;

create or replace function public.admin_create_collector(p_token text,p_name text,p_mobile text,p_pin text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_id uuid;
begin
  perform _check_session(p_token,'admin');
  select id into v_id from profiles where role='collector' and mobile=p_mobile limit 1;
  if v_id is null then
    insert into profiles(customer_id,role,name,mobile,collector_status,pin_hash)
    values ('KWC'||upper(substr(md5(random()::text || clock_timestamp()::text),1,6)),
            'collector',trim(p_name),p_mobile,'approved',crypt(p_pin,gen_salt('bf')))
    returning id into v_id;
  else
    update profiles set name=trim(p_name), collector_status='approved',
      pin_hash=crypt(p_pin,gen_salt('bf')) where id=v_id;
  end if;
  return jsonb_build_object('id',v_id,'name',p_name,'mobile',p_mobile);
end $$;

-- Booking must attach to the SELLER profile even if the same mobile
-- also belongs to a collector profile (based on collector-offers.sql).
create or replace function public.create_booking2(
  p_name text, p_mobile text, p_email text, p_items jsonb,
  p_address text, p_area text, p_date date, p_slot text, p_instructions text,
  p_lat double precision default null, p_lng double precision default null,
  p_referral_code text default null
) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_seller uuid; v_customer text; v_booking text; v_id uuid; item jsonb; v_ref uuid;
  v_is_new boolean := false; v_collector uuid;
begin
  if length(trim(p_name)) < 2 or length(regexp_replace(p_mobile,'\D','','g')) < 10 then
    raise exception 'Invalid name or mobile';
  end if;
  select id, customer_id into v_seller, v_customer from profiles
  where mobile = p_mobile and role = 'seller';
  if v_seller is null then
    v_is_new := true;
    v_customer := 'KW' || upper(substr(md5(random()::text || clock_timestamp()::text),1,6));
    insert into profiles(customer_id, role, name, mobile, email)
    values (v_customer,'seller',trim(p_name),p_mobile,nullif(lower(trim(p_email)),''))
    returning id into v_seller;
  else
    update profiles set email=coalesce(nullif(lower(trim(p_email)),''),email)
    where id=v_seller
      and not exists (select 1 from profiles p2
                      where p2.role='seller' and p2.id<>v_seller
                        and lower(p2.email)=lower(trim(p_email)));
  end if;
  if v_is_new and p_referral_code is not null and length(trim(p_referral_code))>0 then
    select id into v_ref from profiles
    where upper(customer_id)=upper(trim(p_referral_code)) and id<>v_seller;
    if v_ref is not null then
      update profiles set referred_by=v_ref where id=v_seller;
    end if;
  end if;
  v_booking := 'KWB' || upper(substr(md5(random()::text || clock_timestamp()::text),1,8));
  insert into bookings(booking_id, seller_id, address, area, pickup_date, pickup_slot, instructions, pickup_lat, pickup_lng)
  values (v_booking, v_seller, p_address, p_area, p_date, p_slot, p_instructions, p_lat, p_lng)
  returning id into v_id;
  for item in select * from jsonb_array_elements(p_items) loop
    insert into booking_items(booking_id, category, estimated_qty)
    values (v_id, item->>'category', item->>'qty');
  end loop;
  insert into notifications(profile_id,title,body)
  values (v_seller,'Booking received','Your pickup booking '||v_booking||' has been received.');
  perform _notify_push('admin', null, 'New KABEDWOUL booking',
    trim(p_name)||' booked a pickup in '||coalesce(p_area,'Srinagar')||' ('||v_booking||')');
  for v_collector in
    select pr.id from profiles pr
    join collector_aadhaar ca on ca.collector_id = pr.id and ca.status = 'approved'
    where pr.role = 'collector' and pr.collector_status = 'approved' and pr.is_online
  loop
    perform _notify_push('collector', v_collector, 'New Pickup Request 🔔',
      'Pickup in '||coalesce(p_area,'Srinagar')||' ('||v_booking||'). Open KABEDWOUL and Accept to take it.');
  end loop;
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;

revoke all on function public.admin_create_collector2(text,text,text,text,text) from public;
grant execute on function public.admin_create_collector2(text,text,text,text,text) to anon, authenticated;
revoke all on function public.admin_create_collector(text,text,text,text) from public;
grant execute on function public.admin_create_collector(text,text,text,text) to anon, authenticated;
revoke all on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) from public;
grant execute on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) to anon, authenticated;
notify pgrst, 'reload schema';
