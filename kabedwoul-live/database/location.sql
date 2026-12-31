-- Pickup GPS location pin
alter table public.bookings add column if not exists pickup_lat double precision;
alter table public.bookings add column if not exists pickup_lng double precision;

create or replace function public.create_booking2(
  p_name text, p_mobile text, p_email text, p_items jsonb,
  p_address text, p_area text, p_date date, p_slot text, p_instructions text,
  p_lat double precision default null, p_lng double precision default null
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
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;

create or replace function public.collector_bookings(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  return jsonb_build_object('bookings',(select coalesce(jsonb_agg(jsonb_build_object(
      'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
      'pickup_lat',b.pickup_lat,'pickup_lng',b.pickup_lng,
      'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,'instructions',b.instructions,
      'seller_name',s.name,'seller_mobile',s.mobile,'final_amount',b.final_amount,
      'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb) from booking_items i where i.booking_id=b.id)
    ) order by b.created_at desc),'[]'::jsonb)
    from bookings b join profiles s on s.id=b.seller_id where b.collector_id=v_me));
end $$;

revoke all on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision) from public;
grant execute on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision) to anon, authenticated;
notify pgrst, 'reload schema';
