-- Web push notifications
create table if not exists public.push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  role text not null check (role in ('admin','collector','seller')),
  profile_id uuid references public.profiles(id) on delete cascade,
  endpoint text not null unique,
  p256dh text not null,
  auth text not null,
  created_at timestamptz not null default now()
);
alter table public.push_subscriptions enable row level security;

create or replace function public.save_push_subscription(p_token text, p_role text, p_endpoint text, p_p256dh text, p_auth text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_profile uuid;
begin
  v_profile := _check_session(p_token, p_role);
  insert into push_subscriptions(role, profile_id, endpoint, p256dh, auth)
  values (p_role, v_profile, p_endpoint, p_p256dh, p_auth)
  on conflict (endpoint) do update set role=excluded.role, profile_id=excluded.profile_id,
    p256dh=excluded.p256dh, auth=excluded.auth;
  return jsonb_build_object('saved', true);
end $$;

create or replace function public._notify_push(p_role text, p_profile uuid, p_title text, p_body text)
returns void language plpgsql security definer set search_path=public, extensions as $$
declare v_secret text; v_subs jsonb;
begin
  select decrypted_secret into v_secret from vault.decrypted_secrets where name='push_secret';
  if v_secret is null then return; end if;
  select coalesce(jsonb_agg(jsonb_build_object('endpoint',endpoint,'p256dh',p256dh,'auth',auth)),'[]'::jsonb)
  into v_subs from push_subscriptions
  where role=p_role and (p_profile is null or profile_id=p_profile);
  if jsonb_array_length(v_subs)=0 then return; end if;
  perform net.http_post(
    url := 'https://kabedwoul.ainoorsultan11.workers.dev/push',
    headers := jsonb_build_object('Content-Type','application/json','X-Push-Secret',v_secret),
    body := jsonb_build_object('subs',v_subs,'title',p_title,'body',p_body,'url','/')
  );
exception when others then
  return;
end $$;
revoke all on function public._notify_push(text,uuid,text,text) from public, anon, authenticated;
revoke all on function public.save_push_subscription(text,text,text,text,text) from public;
grant execute on function public.save_push_subscription(text,text,text,text,text) to anon, authenticated;

-- new booking -> notify admin
create or replace function public.create_booking2(
  p_name text, p_mobile text, p_email text, p_items jsonb,
  p_address text, p_area text, p_date date, p_slot text, p_instructions text,
  p_lat double precision default null, p_lng double precision default null
) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_seller uuid; v_customer text; v_booking text; v_id uuid; item jsonb;
begin
  if length(trim(p_name)) < 2 or length(regexp_replace(p_mobile,'\D','','g')) < 10 then
    raise exception 'Invalid name or mobile';
  end if;
  select id, customer_id into v_seller, v_customer from profiles where mobile = p_mobile;
  if v_seller is null then
    v_customer := 'KW' || upper(substr(md5(random()::text),1,6));
    insert into profiles(customer_id, role, name, mobile, email)
    values (v_customer,'seller',trim(p_name),p_mobile,nullif(trim(p_email),''))
    returning id into v_seller;
  else
    update profiles set email=coalesce(nullif(trim(p_email),''),email) where id=v_seller;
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
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;

-- assign -> notify collector
create or replace function public.admin_assign(p_token text,p_booking_id text,p_collector_id uuid)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_area text;
begin
  perform _check_session(p_token,'admin');
  update bookings set collector_id=p_collector_id, status='collector_assigned', updated_at=now()
  where booking_id=p_booking_id returning area into v_area;
  if not found then raise exception 'Booking not found'; end if;
  perform _notify_push('collector', p_collector_id, 'New pickup assigned',
    'Booking '||p_booking_id||' in '||coalesce(v_area,'Srinagar')||' is assigned to you.');
  return jsonb_build_object('booking_id',p_booking_id,'status','collector_assigned');
end $$;

-- collector status -> notify seller
create or replace function public.collector_update_status(p_token text,p_booking_id text,p_status text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_seller uuid; v_title text; v_body text;
begin
  v_me := _check_session(p_token,'collector');
  update bookings set status=p_status, updated_at=now()
  where booking_id=p_booking_id and collector_id=v_me
  returning seller_id into v_seller;
  if not found then raise exception 'Booking not assigned to you'; end if;
  if p_status='on_the_way' then
    v_title := 'Collector is on the way';
    v_body := 'Your KABEDWOUL collector is coming for booking '||p_booking_id||'.';
  elsif p_status='arrived' then
    v_title := 'Collector has arrived';
    v_body := 'Your KABEDWOUL collector is at your door for booking '||p_booking_id||'.';
  end if;
  if v_title is not null then
    perform _notify_push('seller', v_seller, v_title, v_body);
  end if;
  return jsonb_build_object('booking_id',p_booking_id,'status',p_status);
end $$;
notify pgrst, 'reload schema';
