-- Public website RPCs (anon-safe, security definer)
create or replace function public.create_booking(
  p_name text, p_mobile text, p_email text, p_items jsonb,
  p_address text, p_area text, p_date date, p_slot text, p_instructions text
) returns jsonb
language plpgsql security definer set search_path = public as $$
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
  end if;
  v_booking := 'KWB' || upper(substr(md5(random()::text || clock_timestamp()::text),1,8));
  insert into bookings(booking_id, seller_id, address, area, pickup_date, pickup_slot, instructions)
  values (v_booking, v_seller, p_address, p_area, p_date, p_slot, p_instructions)
  returning id into v_id;
  for item in select * from jsonb_array_elements(p_items) loop
    insert into booking_items(booking_id, category, estimated_qty)
    values (v_id, item->>'category', item->>'qty');
  end loop;
  insert into notifications(profile_id,title,body)
  values (v_seller,'Booking received','Your pickup booking '||v_booking||' has been received.');
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;

create or replace function public.get_booking_status(p_booking_id text, p_mobile text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r jsonb;
begin
  select jsonb_build_object(
    'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
    'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,
    'total_weight_kg',b.total_weight_kg,'final_amount',b.final_amount,
    'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb)
             from booking_items i where i.booking_id=b.id)
  ) into r
  from bookings b join profiles p on p.id=b.seller_id
  where b.booking_id=p_booking_id and p.mobile=p_mobile;
  if r is null then raise exception 'Booking not found'; end if;
  return r;
end $$;

create or replace function public.cancel_booking(p_booking_id text, p_mobile text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_status text;
begin
  select b.status into v_status from bookings b join profiles p on p.id=b.seller_id
  where b.booking_id=p_booking_id and p.mobile=p_mobile;
  if v_status is null then raise exception 'Booking not found'; end if;
  if v_status in ('completed','payment_verified','cancelled') then
    raise exception 'Booking cannot be cancelled now';
  end if;
  update bookings set status='cancelled', updated_at=now() where booking_id=p_booking_id;
  return jsonb_build_object('booking_id',p_booking_id,'status','cancelled');
end $$;

revoke all on function public.create_booking(text,text,text,jsonb,text,text,date,text,text) from public;
revoke all on function public.get_booking_status(text,text) from public;
revoke all on function public.cancel_booking(text,text) from public;
grant execute on function public.create_booking(text,text,text,jsonb,text,text,date,text,text) to anon, authenticated;
grant execute on function public.get_booking_status(text,text) to anon, authenticated;
grant execute on function public.cancel_booking(text,text) to anon, authenticated;
