-- Collector + Admin panels backend
alter table public.profiles add column if not exists pin_hash text;
create table if not exists public.app_sessions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid references public.profiles(id),
  role text not null,
  token_hash text not null unique,
  expires_at timestamptz not null default now() + interval '7 days',
  created_at timestamptz not null default now()
);
create table if not exists public.app_settings (
  key text primary key, value text not null
);
alter table public.app_sessions enable row level security;
alter table public.app_settings enable row level security;
alter table public.payments add column if not exists otp_code text;

insert into public.app_settings(key,value)
values ('admin_password_hash', crypt('CHANGE_ME_ADMIN_PASSWORD', gen_salt('bf')))
on conflict (key) do nothing;

create or replace function public._new_session(p_profile uuid, p_role text)
returns text language plpgsql security definer set search_path=public as $$
declare v_token text;
begin
  v_token := encode(gen_random_bytes(24),'hex');
  insert into app_sessions(profile_id, role, token_hash)
  values (p_profile, p_role, encode(digest(v_token,'sha256'),'hex'));
  return v_token;
end $$;

create or replace function public._check_session(p_token text, p_role text)
returns uuid language plpgsql security definer set search_path=public as $$
declare v_profile uuid;
begin
  select profile_id into v_profile from app_sessions
  where token_hash = encode(digest(p_token,'sha256'),'hex')
    and role = p_role and expires_at > now();
  if not found then raise exception 'Session expired, login again'; end if;
  return v_profile;
end $$;

create or replace function public.admin_login(p_password text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_hash text;
begin
  select value into v_hash from app_settings where key='admin_password_hash';
  if v_hash is null or crypt(p_password, v_hash) <> v_hash then
    raise exception 'Wrong admin password';
  end if;
  return jsonb_build_object('token', _new_session(null,'admin'), 'role','admin');
end $$;

create or replace function public.collector_login(p_mobile text, p_pin text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_id uuid; v_name text; v_hash text; v_status text;
begin
  select id, name, pin_hash, collector_status into v_id, v_name, v_hash, v_status
  from profiles where mobile=p_mobile and role='collector';
  if v_id is null or v_hash is null or crypt(p_pin, v_hash) <> v_hash then
    raise exception 'Wrong mobile or PIN';
  end if;
  if v_status <> 'approved' then raise exception 'Collector not approved yet'; end if;
  return jsonb_build_object('token', _new_session(v_id,'collector'), 'role','collector','name',v_name);
end $$;

create or replace function public.admin_dashboard(p_token text)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
  perform _check_session(p_token,'admin');
  return jsonb_build_object(
    'stats', jsonb_build_object(
      'total_bookings',(select count(*) from bookings),
      'pending',(select count(*) from bookings where status in ('received','confirmed')),
      'completed',(select count(*) from bookings where status='completed'),
      'customers',(select count(*) from profiles where role='seller'),
      'collectors',(select count(*) from profiles where role='collector'),
      'purchase_total',(select coalesce(sum(amount),0) from payments where verified_at is not null),
      'resale_total',(select coalesce(sum(total_amount),0) from resale_transactions),
      'resale_received',(select coalesce(sum(amount_received),0) from resale_transactions),
      'expenses_total',(select coalesce(sum(amount),0) from expenses)
    ),
    'bookings',(select coalesce(jsonb_agg(jsonb_build_object(
        'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
        'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,'instructions',b.instructions,
        'seller_name',s.name,'seller_mobile',s.mobile,'collector_id',b.collector_id,
        'collector_name',c.name,'final_amount',b.final_amount,'total_weight_kg',b.total_weight_kg,
        'created_at',b.created_at,
        'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb) from booking_items i where i.booking_id=b.id)
      ) order by b.created_at desc),'[]'::jsonb)
      from bookings b join profiles s on s.id=b.seller_id left join profiles c on c.id=b.collector_id),
    'collectors',(select coalesce(jsonb_agg(jsonb_build_object('id',id,'name',name,'mobile',mobile,'status',collector_status) order by created_at),'[]'::jsonb)
      from profiles where role='collector'),
    'inventory',(select coalesce(jsonb_agg(jsonb_build_object('category',category,'quantity_kg',quantity_kg) order by category),'[]'::jsonb) from inventory),
    'resale',(select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at desc),'[]'::jsonb) from resale_transactions r),
    'expenses',(select coalesce(jsonb_agg(to_jsonb(e) order by e.created_at desc),'[]'::jsonb) from expenses e)
  );
end $$;

create or replace function public.admin_create_collector(p_token text,p_name text,p_mobile text,p_pin text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_id uuid;
begin
  perform _check_session(p_token,'admin');
  insert into profiles(customer_id,role,name,mobile,collector_status,pin_hash)
  values ('KWC'||upper(substr(md5(random()::text),1,6)),'collector',trim(p_name),p_mobile,'approved',crypt(p_pin,gen_salt('bf')))
  on conflict (mobile) do update set name=excluded.name, role='collector',
    collector_status='approved', pin_hash=excluded.pin_hash
  returning id into v_id;
  return jsonb_build_object('id',v_id,'name',p_name,'mobile',p_mobile);
end $$;

create or replace function public.admin_assign(p_token text,p_booking_id text,p_collector_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
  perform _check_session(p_token,'admin');
  update bookings set collector_id=p_collector_id, status='collector_assigned', updated_at=now()
  where booking_id=p_booking_id;
  if not found then raise exception 'Booking not found'; end if;
  return jsonb_build_object('booking_id',p_booking_id,'status','collector_assigned');
end $$;

create or replace function public.admin_update_status(p_token text,p_booking_id text,p_status text)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
  perform _check_session(p_token,'admin');
  update bookings set status=p_status, updated_at=now() where booking_id=p_booking_id;
  if not found then raise exception 'Booking not found'; end if;
  return jsonb_build_object('booking_id',p_booking_id,'status',p_status);
end $$;

create or replace function public.admin_add_resale(p_token text,p_buyer text,p_category text,p_qty numeric,p_rate numeric,p_received numeric)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
  perform _check_session(p_token,'admin');
  insert into resale_transactions(buyer_name,category,quantity_kg,rate_per_kg,total_amount,amount_received)
  values (p_buyer,p_category,p_qty,p_rate,p_qty*p_rate,coalesce(p_received,0));
  update inventory set quantity_kg=greatest(0,quantity_kg-p_qty), updated_at=now() where category=p_category;
  return jsonb_build_object('ok',true);
end $$;

create or replace function public.admin_add_expense(p_token text,p_title text,p_amount numeric,p_category text)
returns jsonb language plpgsql security definer set search_path=public as $$
begin
  perform _check_session(p_token,'admin');
  insert into expenses(title,amount,category) values (p_title,p_amount,p_category);
  return jsonb_build_object('ok',true);
end $$;

create or replace function public.collector_bookings(p_token text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  return jsonb_build_object('bookings',(select coalesce(jsonb_agg(jsonb_build_object(
      'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
      'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,'instructions',b.instructions,
      'seller_name',s.name,'seller_mobile',s.mobile,'final_amount',b.final_amount,
      'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb) from booking_items i where i.booking_id=b.id)
    ) order by b.created_at desc),'[]'::jsonb)
    from bookings b join profiles s on s.id=b.seller_id where b.collector_id=v_me));
end $$;

create or replace function public.collector_update_status(p_token text,p_booking_id text,p_status text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  update bookings set status=p_status, updated_at=now()
  where booking_id=p_booking_id and collector_id=v_me;
  if not found then raise exception 'Booking not assigned to you'; end if;
  return jsonb_build_object('booking_id',p_booking_id,'status',p_status);
end $$;

create or replace function public.collector_submit_payment(p_token text,p_booking_id text,p_items jsonb,p_amount numeric,p_method text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_me uuid; v_bid uuid; item jsonb; v_otp text; v_total numeric := 0;
begin
  v_me := _check_session(p_token,'collector');
  select id into v_bid from bookings where booking_id=p_booking_id and collector_id=v_me;
  if v_bid is null then raise exception 'Booking not assigned to you'; end if;
  for item in select * from jsonb_array_elements(p_items) loop
    update booking_items set actual_weight_kg=(item->>'actual_weight_kg')::numeric
    where booking_id=v_bid and category=item->>'category';
    v_total := v_total + coalesce((item->>'actual_weight_kg')::numeric,0);
  end loop;
  v_otp := lpad((floor(random()*900000)+100000)::int::text,6,'0');
  insert into payments(booking_id,amount,method,otp_hash,otp_code,otp_expires_at,otp_attempts)
  values (v_bid,p_amount,p_method,crypt(v_otp,gen_salt('bf')),v_otp,now()+interval '15 minutes',0)
  on conflict (booking_id) do update set amount=excluded.amount, method=excluded.method,
    otp_hash=excluded.otp_hash, otp_code=excluded.otp_code,
    otp_expires_at=excluded.otp_expires_at, otp_attempts=0, verified_at=null;
  update bookings set status='payment_verification_pending', final_amount=p_amount,
    total_weight_kg=v_total, payment_method=p_method, updated_at=now() where id=v_bid;
  return jsonb_build_object('booking_id',p_booking_id,'status','payment_verification_pending',
    'note','OTP seller ko WhatsApp par jayega; abhi seller apni tracking screen par OTP dekhega');
end $$;

create or replace function public.collector_verify_otp(p_token text,p_booking_id text,p_otp text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_me uuid; v_bid uuid; v_hash text; v_exp timestamptz; item record;
begin
  v_me := _check_session(p_token,'collector');
  select b.id, pay.otp_hash, pay.otp_expires_at into v_bid, v_hash, v_exp
  from bookings b join payments pay on pay.booking_id=b.id
  where b.booking_id=p_booking_id and b.collector_id=v_me;
  if v_bid is null then raise exception 'Booking not assigned to you'; end if;
  if v_exp < now() then raise exception 'OTP expired, submit payment again'; end if;
  if crypt(p_otp, v_hash) <> v_hash then
    update payments set otp_attempts=otp_attempts+1 where booking_id=v_bid;
    raise exception 'Wrong OTP';
  end if;
  update payments set verified_at=now(), otp_code=null where booking_id=v_bid;
  update bookings set status='completed', updated_at=now() where id=v_bid;
  for item in select category, actual_weight_kg from booking_items where booking_id=v_bid loop
    update inventory set quantity_kg=quantity_kg+coalesce(item.actual_weight_kg,0), updated_at=now()
    where category=item.category;
  end loop;
  return jsonb_build_object('booking_id',p_booking_id,'status','completed');
end $$;

-- seller tracking also returns OTP while payment verification is pending (interim until WhatsApp OTP)
create or replace function public.get_booking_status(p_booking_id text, p_mobile text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r jsonb;
begin
  select jsonb_build_object(
    'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
    'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,
    'total_weight_kg',b.total_weight_kg,'final_amount',b.final_amount,
    'payment_otp',case when b.status='payment_verification_pending' then pay.otp_code else null end,
    'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb)
             from booking_items i where i.booking_id=b.id)
  ) into r
  from bookings b join profiles p on p.id=b.seller_id
  left join payments pay on pay.booking_id=b.id
  where b.booking_id=p_booking_id and p.mobile=p_mobile;
  if r is null then raise exception 'Booking not found'; end if;
  return r;
end $$;

do $$
declare f text;
begin
  foreach f in array array[
    'admin_login(text)','collector_login(text,text)','admin_dashboard(text)',
    'admin_create_collector(text,text,text,text)','admin_assign(text,text,uuid)',
    'admin_update_status(text,text,text)','admin_add_resale(text,text,text,numeric,numeric,numeric)',
    'admin_add_expense(text,text,numeric,text)','collector_bookings(text)',
    'collector_update_status(text,text,text)','collector_submit_payment(text,text,jsonb,numeric,text)',
    'collector_verify_otp(text,text,text)']
  loop
    execute format('revoke all on function public.%s from public', f);
    execute format('grant execute on function public.%s to anon, authenticated', f);
  end loop;
end $$;
revoke all on function public._new_session(uuid,text) from public, anon, authenticated;
revoke all on function public._check_session(text,text) from public, anon, authenticated;
