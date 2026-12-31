-- KABEDWOUL Rapido-style collector pickup offers (2026-12-31)
-- New unassigned bookings are offered to ALL online + Aadhaar-approved
-- collectors. First to Accept wins atomically; Decline hides it for that
-- collector only. Admin manual assign remains as fallback (Aadhaar-gated).
-- Seller phone is never exposed in offers — only after acceptance, via the
-- existing collector_bookings RPC.

alter table public.profiles add column if not exists is_online boolean not null default true;

create table if not exists public.collector_declines (
  booking_id uuid not null references public.bookings(id) on delete cascade,
  collector_id uuid not null references public.profiles(id) on delete cascade,
  declined_at timestamptz not null default now(),
  primary key (booking_id, collector_id)
);
alter table public.collector_declines enable row level security;
revoke all on public.collector_declines from anon, authenticated, public;

-- helper: is this collector allowed to receive offers?
create or replace function public._collector_offer_eligible(p_collector uuid)
returns boolean language sql stable security definer set search_path=public as $$
  select exists (
    select 1 from profiles pr
    join collector_aadhaar ca on ca.collector_id = pr.id and ca.status = 'approved'
    where pr.id = p_collector and pr.role = 'collector'
      and pr.collector_status = 'approved' and pr.is_online
  );
$$;
revoke all on function public._collector_offer_eligible(uuid) from public, anon, authenticated;

create or replace function public.collector_set_online(p_token text, p_online boolean)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  update profiles set is_online = coalesce(p_online, true) where id = v_me;
  return jsonb_build_object('online', coalesce(p_online, true));
end $$;

create or replace function public.collector_offers(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_online boolean; v_approved boolean;
begin
  v_me := _check_session(p_token,'collector');
  select is_online into v_online from profiles where id = v_me;
  v_approved := exists (select 1 from collector_aadhaar
                        where collector_id = v_me and status = 'approved');
  if not (coalesce(v_online,true) and v_approved) then
    return jsonb_build_object('online', coalesce(v_online,true),
                              'aadhaar_approved', v_approved, 'offers', '[]'::jsonb);
  end if;
  return jsonb_build_object('online', true, 'aadhaar_approved', true, 'offers',
    (select coalesce(jsonb_agg(jsonb_build_object(
        'booking_id', b.booking_id, 'area', b.area, 'address', b.address,
        'pickup_date', b.pickup_date, 'pickup_slot', b.pickup_slot,
        'instructions', b.instructions, 'created_at', b.created_at,
        'items', (select coalesce(jsonb_agg(jsonb_build_object(
                    'category', i.category, 'qty', i.estimated_qty)), '[]'::jsonb)
                  from booking_items i where i.booking_id = b.id)
      ) order by b.created_at desc), '[]'::jsonb)
     from bookings b
     where b.collector_id is null
       and b.status in ('received','confirmed')
       and not exists (select 1 from collector_declines d
                       where d.booking_id = b.id and d.collector_id = v_me)));
end $$;

create or replace function public.collector_accept_offer(p_token text, p_booking_id text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_seller uuid; v_name text;
begin
  v_me := _check_session(p_token,'collector');
  if not _collector_offer_eligible(v_me) then
    raise exception 'Complete Aadhaar verification and stay online to accept pickups.';
  end if;
  -- atomic: only succeeds while still unassigned; concurrent accepts lose
  update bookings set collector_id = v_me, status = 'collector_assigned', updated_at = now()
   where booking_id = p_booking_id and collector_id is null
     and status in ('received','confirmed')
     and not exists (select 1 from collector_declines d
                     where d.booking_id = bookings.id and d.collector_id = v_me)
  returning seller_id into v_seller;
  if not found then
    raise exception 'Already taken — another collector accepted this pickup.';
  end if;
  select name into v_name from profiles where id = v_me;
  perform _notify_push('seller', v_seller, 'Collector assigned',
    coalesce(v_name,'Your collector') || ' will collect your scrap for booking ' || p_booking_id || '.');
  perform _notify_push('admin', null, 'Pickup accepted',
    coalesce(v_name,'A collector') || ' accepted booking ' || p_booking_id || '.');
  return jsonb_build_object('booking_id', p_booking_id, 'status', 'collector_assigned');
end $$;

create or replace function public.collector_decline_offer(p_token text, p_booking_id text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid;
begin
  v_me := _check_session(p_token,'collector');
  select id into v_bid from bookings where booking_id = p_booking_id;
  if v_bid is null then raise exception 'Booking not found'; end if;
  insert into collector_declines(booking_id, collector_id) values (v_bid, v_me)
  on conflict do nothing;
  return jsonb_build_object('booking_id', p_booking_id, 'declined', true);
end $$;

-- New booking -> push offer to every online + Aadhaar-approved collector
-- (plus existing admin push). Based on referral.sql create_booking2.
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
  select id, customer_id into v_seller, v_customer from profiles where mobile = p_mobile;
  if v_seller is null then
    v_is_new := true;
    v_customer := 'KW' || upper(substr(md5(random()::text),1,6));
    insert into profiles(customer_id, role, name, mobile, email)
    values (v_customer,'seller',trim(p_name),p_mobile,nullif(trim(p_email),''))
    returning id into v_seller;
  else
    update profiles set email=coalesce(nullif(trim(p_email),''),email) where id=v_seller;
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

grant execute on function public.collector_set_online(text,boolean) to anon, authenticated;
grant execute on function public.collector_offers(text) to anon, authenticated;
grant execute on function public.collector_accept_offer(text,text) to anon, authenticated;
grant execute on function public.collector_decline_offer(text,text) to anon, authenticated;
revoke all on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) from public;
grant execute on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) to anon, authenticated;
notify pgrst, 'reload schema';
