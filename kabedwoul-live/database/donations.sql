-- KABEDWOUL Donation Pickup / Sadqa Jariya (2026-12-31)
-- Voluntary donation of used clothes/shoes/electronics/etc for poor families.
-- Separate from scrap booking (which excludes clothes/shoes). No payment to donor.
-- Donation pickups are offered Rapido-style to online + Aadhaar-approved
-- collectors, labelled DONATION; admin can also assign manually (backup).

create table if not exists public.donations (
  id uuid primary key default gen_random_uuid(),
  donation_id text unique not null,
  donor_name text not null,
  donor_mobile text not null,
  donor_email text,
  address text not null,
  area text,
  items jsonb not null default '[]'::jsonb,
  quantity text,
  pickup_date date,
  pickup_slot text,
  note text,
  status text not null default 'received' check (status in
    ('received','pickup_scheduled','collected','delivered','cancelled')),
  collector_id uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.donations enable row level security;
revoke all on public.donations from anon, authenticated, public;

create table if not exists public.donation_declines (
  donation_id uuid not null references public.donations(id) on delete cascade,
  collector_id uuid not null references public.profiles(id) on delete cascade,
  declined_at timestamptz not null default now(),
  primary key (donation_id, collector_id)
);
alter table public.donation_declines enable row level security;
revoke all on public.donation_declines from anon, authenticated, public;

create or replace function public.create_donation(
  p_name text, p_mobile text, p_email text, p_items jsonb, p_quantity text,
  p_address text, p_area text, p_date date, p_slot text, p_note text
) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare v_id text; v_collector uuid; v_items jsonb;
begin
  if length(trim(coalesce(p_name,''))) < 2
     or length(regexp_replace(coalesce(p_mobile,''),'\D','','g')) < 10 then
    raise exception 'Invalid name or mobile';
  end if;
  if length(trim(coalesce(p_address,''))) < 5 then
    raise exception 'Please enter your full address';
  end if;
  select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) into v_items
  from jsonb_array_elements_text(coalesce(p_items,'[]'::jsonb)) x
  where x in ('Clothes','Shoes','Electronics','Toys','Books','Household items','Other');
  if jsonb_array_length(v_items) = 0 then
    raise exception 'Please select at least one item type';
  end if;
  v_id := 'KWD' || upper(substr(md5(random()::text || clock_timestamp()::text),1,8));
  insert into donations(donation_id, donor_name, donor_mobile, donor_email,
                        address, area, items, quantity, pickup_date, pickup_slot, note)
  values (v_id, trim(p_name), p_mobile, nullif(trim(coalesce(p_email,'')),''),
          trim(p_address), nullif(trim(coalesce(p_area,'')),''), v_items,
          nullif(trim(coalesce(p_quantity,'')),''), p_date, p_slot,
          nullif(trim(coalesce(p_note,'')),''));
  perform _notify_push('admin', null, 'New donation pickup 🤲',
    trim(p_name)||' wants to donate in '||coalesce(nullif(trim(coalesce(p_area,'')),''),'Srinagar')||' ('||v_id||')');
  for v_collector in
    select pr.id from profiles pr
    join collector_aadhaar ca on ca.collector_id = pr.id and ca.status = 'approved'
    where pr.role = 'collector' and pr.collector_status = 'approved' and pr.is_online
  loop
    perform _notify_push('collector', v_collector, 'DONATION Pickup Request 🤲',
      'Donation pickup in '||coalesce(nullif(trim(coalesce(p_area,'')),''),'Srinagar')||' ('||v_id||'). Open KABEDWOUL and Accept to take it.');
  end loop;
  return jsonb_build_object('donation_id', v_id, 'status', 'received');
end $$;

create or replace function public.admin_donations(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
begin
  perform _check_session(p_token,'admin');
  return jsonb_build_object('donations',
    (select coalesce(jsonb_agg(jsonb_build_object(
        'donation_id', d.donation_id, 'donor_name', d.donor_name,
        'donor_mobile', d.donor_mobile, 'donor_email', d.donor_email,
        'address', d.address, 'area', d.area, 'items', d.items,
        'quantity', d.quantity, 'pickup_date', d.pickup_date,
        'pickup_slot', d.pickup_slot, 'note', d.note, 'status', d.status,
        'collector_id', d.collector_id,
        'collector_name', (select name from profiles where id = d.collector_id),
        'created_at', d.created_at) order by d.created_at desc), '[]'::jsonb)
     from donations d));
end $$;

create or replace function public.admin_donation_update(
  p_token text, p_donation_id text, p_status text, p_collector_id uuid default null,
  p_set_collector boolean default false
) returns jsonb language plpgsql security definer set search_path=public, extensions as $$
begin
  perform _check_session(p_token,'admin');
  if p_status not in ('received','pickup_scheduled','collected','delivered','cancelled') then
    raise exception 'Invalid status';
  end if;
  if p_set_collector and p_collector_id is not null and not exists (
    select 1 from profiles pr
    join collector_aadhaar ca on ca.collector_id = pr.id and ca.status = 'approved'
    where pr.id = p_collector_id and pr.role = 'collector' and pr.collector_status = 'approved'
  ) then
    raise exception 'Collector Aadhaar verification is not approved yet. Approve Aadhaar before assigning pickups.';
  end if;
  update donations set status = p_status, updated_at = now(),
    collector_id = case when p_set_collector then p_collector_id else collector_id end
  where donation_id = p_donation_id;
  if not found then raise exception 'Donation not found'; end if;
  if p_set_collector and p_collector_id is not null then
    perform _notify_push('collector', p_collector_id, 'DONATION pickup assigned 🤲',
      'Admin assigned donation pickup '||p_donation_id||' to you.');
  end if;
  return jsonb_build_object('donation_id', p_donation_id, 'status', p_status);
end $$;

create or replace function public.collector_donations(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  return jsonb_build_object('donations',
    (select coalesce(jsonb_agg(jsonb_build_object(
        'donation_id', d.donation_id, 'donor_name', d.donor_name,
        'donor_mobile', d.donor_mobile, 'address', d.address, 'area', d.area,
        'items', d.items, 'quantity', d.quantity, 'pickup_date', d.pickup_date,
        'pickup_slot', d.pickup_slot, 'note', d.note, 'status', d.status,
        'created_at', d.created_at) order by d.created_at desc), '[]'::jsonb)
     from donations d where d.collector_id = v_me
       and d.status in ('pickup_scheduled','collected','delivered')));
end $$;

create or replace function public.collector_donation_collected(p_token text, p_donation_id text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  update donations set status = 'collected', updated_at = now()
  where donation_id = p_donation_id and collector_id = v_me
    and status = 'pickup_scheduled';
  if not found then raise exception 'Donation pickup not assigned to you'; end if;
  perform _notify_push('admin', null, 'Donation collected 🤲',
    'Donation '||p_donation_id||' has been collected.');
  return jsonb_build_object('donation_id', p_donation_id, 'status', 'collected');
end $$;

-- Offers now include donations (kind='donation'), donor phone hidden until accept.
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
    (select coalesce(jsonb_agg(o order by (o->>'created_at') desc), '[]'::jsonb)
     from (
       select jsonb_build_object(
        'kind','booking','booking_id', b.booking_id, 'area', b.area, 'address', b.address,
        'pickup_date', b.pickup_date, 'pickup_slot', b.pickup_slot,
        'instructions', b.instructions, 'created_at', b.created_at,
        'items', (select coalesce(jsonb_agg(jsonb_build_object(
                    'category', i.category, 'qty', i.estimated_qty)), '[]'::jsonb)
                  from booking_items i where i.booking_id = b.id)) as o
       from bookings b
       where b.collector_id is null and b.status in ('received','confirmed')
         and not exists (select 1 from collector_declines d
                         where d.booking_id = b.id and d.collector_id = v_me)
       union all
       select jsonb_build_object(
        'kind','donation','booking_id', dn.donation_id, 'area', dn.area, 'address', dn.address,
        'pickup_date', dn.pickup_date, 'pickup_slot', dn.pickup_slot,
        'instructions', dn.note, 'created_at', dn.created_at,
        'items', (select coalesce(jsonb_agg(jsonb_build_object(
                    'category', x, 'qty', dn.quantity)), '[]'::jsonb)
                  from jsonb_array_elements_text(dn.items) x))
       from donations dn
       where dn.collector_id is null and dn.status = 'received'
         and not exists (select 1 from donation_declines dd
                         where dd.donation_id = dn.id and dd.collector_id = v_me)
     ) s));
end $$;

create or replace function public.collector_accept_offer(p_token text, p_booking_id text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_seller uuid; v_name text;
begin
  v_me := _check_session(p_token,'collector');
  if not _collector_offer_eligible(v_me) then
    raise exception 'Complete Aadhaar verification and stay online to accept pickups.';
  end if;
  select name into v_name from profiles where id = v_me;
  if p_booking_id like 'KWD%' then
    update donations set collector_id = v_me, status = 'pickup_scheduled', updated_at = now()
     where donation_id = p_booking_id and collector_id is null and status = 'received'
       and not exists (select 1 from donation_declines dd
                       where dd.donation_id = donations.id and dd.collector_id = v_me);
    if not found then
      raise exception 'Already taken — another collector accepted this pickup.';
    end if;
    perform _notify_push('admin', null, 'Donation pickup accepted 🤲',
      coalesce(v_name,'A collector') || ' accepted donation ' || p_booking_id || '.');
    return jsonb_build_object('booking_id', p_booking_id, 'status', 'pickup_scheduled', 'kind', 'donation');
  end if;
  update bookings set collector_id = v_me, status = 'collector_assigned', updated_at = now()
   where booking_id = p_booking_id and collector_id is null
     and status in ('received','confirmed')
     and not exists (select 1 from collector_declines d
                     where d.booking_id = bookings.id and d.collector_id = v_me)
  returning seller_id into v_seller;
  if not found then
    raise exception 'Already taken — another collector accepted this pickup.';
  end if;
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
  if p_booking_id like 'KWD%' then
    select id into v_bid from donations where donation_id = p_booking_id;
    if v_bid is null then raise exception 'Donation not found'; end if;
    insert into donation_declines(donation_id, collector_id) values (v_bid, v_me)
    on conflict do nothing;
    return jsonb_build_object('booking_id', p_booking_id, 'declined', true);
  end if;
  select id into v_bid from bookings where booking_id = p_booking_id;
  if v_bid is null then raise exception 'Booking not found'; end if;
  insert into collector_declines(booking_id, collector_id) values (v_bid, v_me)
  on conflict do nothing;
  return jsonb_build_object('booking_id', p_booking_id, 'declined', true);
end $$;

grant execute on function public.create_donation(text,text,text,jsonb,text,text,text,date,text,text) to anon, authenticated;
grant execute on function public.admin_donations(text) to anon, authenticated;
grant execute on function public.admin_donation_update(text,text,text,uuid,boolean) to anon, authenticated;
grant execute on function public.collector_donations(text) to anon, authenticated;
grant execute on function public.collector_donation_collected(text,text) to anon, authenticated;
notify pgrst, 'reload schema';
