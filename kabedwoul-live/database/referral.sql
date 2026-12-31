-- Eco Hero referral
alter table public.profiles add column if not exists referred_by uuid references public.profiles(id);

drop function if exists public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision);
create or replace function public.create_booking2(
  p_name text, p_mobile text, p_email text, p_items jsonb,
  p_address text, p_area text, p_date date, p_slot text, p_instructions text,
  p_lat double precision default null, p_lng double precision default null,
  p_referral_code text default null
) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_seller uuid; v_customer text; v_booking text; v_id uuid; item jsonb; v_ref uuid; v_is_new boolean := false;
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
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;
revoke all on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) from public;
grant execute on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) to anon, authenticated;

create or replace function public.seller_referral(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_code text; v_name text; v_count int;
begin
  v_me := _check_session(p_token,'seller');
  select customer_id, name into v_code, v_name from profiles where id=v_me;
  select count(*) into v_count from profiles where referred_by=v_me;
  return jsonb_build_object('referral_code',v_code,'name',v_name,'referrals',v_count,'target',5);
end $$;
revoke all on function public.seller_referral(text) from public;
grant execute on function public.seller_referral(text) to anon, authenticated;
notify pgrst, 'reload schema';
