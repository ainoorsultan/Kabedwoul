-- KABEDWOUL AI & ML + security hardening (2026-12-31) free, no external API
alter table public.profiles add column if not exists last_lat double precision;
alter table public.profiles add column if not exists last_lng double precision;
alter table public.profiles add column if not exists last_location_at timestamptz;
alter table public.bookings add column if not exists suspicious_score int not null default 0;
alter table public.bookings add column if not exists suspicious_reasons text;
alter table public.bookings add column if not exists priority_collector_id uuid references public.profiles(id);
alter table public.bookings add column if not exists offer_priority_until timestamptz;

create table if not exists public.admin_login_attempts(
  id uuid primary key default gen_random_uuid(),
  attempted_at timestamptz not null default now(),
  success boolean not null default false);
alter table public.admin_login_attempts enable row level security;
revoke all on public.admin_login_attempts from anon, authenticated, public;

insert into public.app_settings(key,value) values
('indicative_rates','{"Plastic":[8,15],"Iron":[25,35],"Copper":[450,600],"Aluminium":[90,130],"Other Metals":[40,120],"Cardboard":[8,14],"Newspaper":[12,18],"Paper":[8,14],"E-waste":[20,80]}')
on conflict(key) do nothing;

create or replace function public.get_indicative_rates()
returns jsonb language sql stable security definer set search_path=public as $$
  select coalesce((select value::jsonb from app_settings where key='indicative_rates'),'{}'::jsonb);
$$;
grant execute on function public.get_indicative_rates() to anon, authenticated;

create or replace function public.admin_set_rates(p_token text, p_rates jsonb)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
begin
  perform _check_session(p_token,'admin');
  if p_rates is null or jsonb_typeof(p_rates)<>'object' then raise exception 'Invalid rates'; end if;
  insert into app_settings(key,value) values('indicative_rates',p_rates::text)
  on conflict(key) do update set value=excluded.value;
  return jsonb_build_object('saved',true,'rates',p_rates);
end $$;
grant execute on function public.admin_set_rates(text,jsonb) to anon, authenticated;

create or replace function public.collector_update_location(p_token text,p_lat double precision,p_lng double precision)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_me uuid;
begin
  v_me:=_check_session(p_token,'collector');
  if p_lat is null or p_lng is null or p_lat<-90 or p_lat>90 or p_lng<-180 or p_lng>180 then
    raise exception 'Invalid location'; end if;
  update profiles set last_lat=p_lat,last_lng=p_lng,last_location_at=now() where id=v_me;
  return jsonb_build_object('saved',true);
end $$;
grant execute on function public.collector_update_location(text,double precision,double precision) to anon, authenticated;

-- distance km helper
create or replace function public._distance_km(lat1 double precision,lng1 double precision,lat2 double precision,lng2 double precision)
returns double precision language sql immutable as $$
  select 6371*2*asin(sqrt(
    power(sin(radians(lat2-lat1)/2),2)+
    cos(radians(lat1))*cos(radians(lat2))*power(sin(radians(lng2-lng1)/2),2)));
$$;
revoke all on function public._distance_km(double precision,double precision,double precision,double precision) from public,anon,authenticated;

-- admin_dashboard: add suspicious fields + rates
create or replace function public.admin_dashboard(p_token text)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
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
      'expenses_total',(select coalesce(sum(amount),0) from expenses)),
    'indicative_rates', get_indicative_rates(),
    'bookings',(select coalesce(jsonb_agg(jsonb_build_object(
        'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
        'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,'instructions',b.instructions,
        'seller_name',s.name,'seller_mobile',s.mobile,'collector_id',b.collector_id,
        'collector_name',c.name,'final_amount',b.final_amount,'total_weight_kg',b.total_weight_kg,
        'created_at',b.created_at,'suspicious_score',b.suspicious_score,
        'suspicious_reasons',b.suspicious_reasons,
        'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb) from booking_items i where i.booking_id=b.id)
      ) order by b.created_at desc),'[]'::jsonb)
      from bookings b join profiles s on s.id=b.seller_id left join profiles c on c.id=b.collector_id),
    'collectors',(select coalesce(jsonb_agg(jsonb_build_object('id',id,'name',name,'mobile',mobile,'status',collector_status) order by created_at),'[]'::jsonb)
      from profiles where role='collector'),
    'inventory',(select coalesce(jsonb_agg(jsonb_build_object('category',category,'quantity_kg',quantity_kg) order by category),'[]'::jsonb) from inventory),
    'resale',(select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at desc),'[]'::jsonb) from resale_transactions r),
    'expenses',(select coalesce(jsonb_agg(to_jsonb(e) order by e.created_at desc),'[]'::jsonb) from expenses e));
end $$;

-- collector_offers with smart matching priority window + distance
create or replace function public.collector_offers(p_token text)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_me uuid; v_online boolean; v_approved boolean; v_lat double precision; v_lng double precision;
begin
  v_me:=_check_session(p_token,'collector');
  select is_online,last_lat,last_lng into v_online,v_lat,v_lng from profiles where id=v_me;
  v_approved:=exists(select 1 from collector_aadhaar where collector_id=v_me and status='approved');
  if not (coalesce(v_online,true) and v_approved) then
    return jsonb_build_object('online',coalesce(v_online,true),'aadhaar_approved',v_approved,'offers','[]'::jsonb);
  end if;
  return jsonb_build_object('online',true,'aadhaar_approved',true,'offers',
    (select coalesce(jsonb_agg(jsonb_build_object(
        'booking_id',b.booking_id,'area',b.area,'address',b.address,
        'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,
        'instructions',b.instructions,'created_at',b.created_at,
        'distance_km', case when v_lat is not null and b.pickup_lat is not null
          then round(_distance_km(v_lat,v_lng,b.pickup_lat,b.pickup_lng)::numeric,1) else null end,
        'priority', (b.priority_collector_id=v_me and b.offer_priority_until>now()),
        'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty)),'[]'::jsonb)
                  from booking_items i where i.booking_id=b.id)
      ) order by b.created_at desc),'[]'::jsonb)
     from bookings b
     where b.collector_id is null and b.status in ('received','confirmed')
       and not exists(select 1 from collector_declines d where d.booking_id=b.id and d.collector_id=v_me)
       and (b.priority_collector_id is null or b.priority_collector_id=v_me or b.offer_priority_until is null or b.offer_priority_until<=now())));
end $$;

-- create_booking2: flood limit, suspicious scoring, smart matching
create or replace function public.create_booking2(
  p_name text,p_mobile text,p_email text,p_items jsonb,p_address text,p_area text,
  p_date date,p_slot text,p_instructions text,
  p_lat double precision default null,p_lng double precision default null,
  p_referral_code text default null) returns jsonb
language plpgsql security definer set search_path=public,extensions as $$
declare
  v_seller uuid; v_customer text; v_booking text; v_id uuid; item jsonb; v_ref uuid;
  v_is_new boolean:=false; v_collector uuid; v_priority uuid; v_score int:=0;
  v_reasons text[]:='{}'; v_recent int; v_cancels int; v_digits text;
begin
  if length(trim(p_name))<2 or length(regexp_replace(p_mobile,'\D','','g'))<10 then
    raise exception 'Invalid name or mobile'; end if;
  v_digits:=right(regexp_replace(p_mobile,'\D','','g'),10);
  -- booking flood limit
  select count(*) into v_recent from bookings b join profiles s on s.id=b.seller_id
   where right(regexp_replace(s.mobile,'\D','','g'),10)=v_digits and b.created_at>now()-interval '1 hour';
  if v_recent>=5 then raise exception 'Too many bookings from this number in the last hour. Please wait a little and try again, or track your existing booking.'; end if;
  -- suspicious scoring (flag only, never auto-cancel)
  select count(*) into v_recent from bookings b join profiles s on s.id=b.seller_id
   where right(regexp_replace(s.mobile,'\D','','g'),10)=v_digits and b.created_at>now()-interval '24 hours';
  if v_recent>=3 then v_score:=v_score+30; v_reasons:=array_append(v_reasons,'Many bookings from same mobile in 24 hours ('||v_recent||')'); end if;
  select count(*) into v_cancels from bookings
   where lower(trim(address))=lower(trim(p_address)) and status='cancelled' and created_at>now()-interval '30 days';
  if v_cancels>=2 then v_score:=v_score+40; v_reasons:=array_append(v_reasons,'Same address had '||v_cancels||' cancelled bookings'); end if;
  if trim(p_name) !~* '[aeiou]' or trim(p_name) ~ '(.)\1\1\1' then
    v_score:=v_score+20; v_reasons:=array_append(v_reasons,'Name looks like gibberish'); end if;
  if length(trim(p_address))<12 or trim(p_address) ~ '(.)\1\1\1\1' then
    v_score:=v_score+20; v_reasons:=array_append(v_reasons,'Address looks incomplete or gibberish'); end if;
  if v_digits ~ '^(\d)\1{9}$' or v_digits in ('1234567890','0987654321','9999999999','8888888888') then
    v_score:=v_score+30; v_reasons:=array_append(v_reasons,'Mobile number looks fake'); end if;

  select id,customer_id into v_seller,v_customer from profiles where mobile=p_mobile and role='seller';
  if v_seller is null then
    v_is_new:=true;
    v_customer:='KW'||upper(substr(md5(random()::text),1,6));
    insert into profiles(customer_id,role,name,mobile,email)
    values(v_customer,'seller',trim(p_name),p_mobile,nullif(trim(p_email),''))
    returning id into v_seller;
  else
    update profiles set email=coalesce(nullif(trim(p_email),''),email) where id=v_seller;
  end if;
  if v_is_new and p_referral_code is not null and length(trim(p_referral_code))>0 then
    select id into v_ref from profiles where upper(customer_id)=upper(trim(p_referral_code)) and id<>v_seller;
    if v_ref is not null then update profiles set referred_by=v_ref where id=v_seller; end if;
  end if;
  -- smart matching: nearest online approved collector with fresh location
  if p_lat is not null and p_lng is not null then
    select pr.id into v_priority from profiles pr
    join collector_aadhaar ca on ca.collector_id=pr.id and ca.status='approved'
    where pr.role='collector' and pr.collector_status='approved' and pr.is_online
      and pr.last_lat is not null and pr.last_location_at>now()-interval '24 hours'
    order by _distance_km(p_lat,p_lng,pr.last_lat,pr.last_lng) asc limit 1;
  end if;
  v_booking:='KWB'||upper(substr(md5(random()::text||clock_timestamp()::text),1,8));
  insert into bookings(booking_id,seller_id,address,area,pickup_date,pickup_slot,instructions,pickup_lat,pickup_lng,
                       suspicious_score,suspicious_reasons,priority_collector_id,offer_priority_until)
  values(v_booking,v_seller,p_address,p_area,p_date,p_slot,p_instructions,p_lat,p_lng,
         v_score,nullif(array_to_string(v_reasons,'; '),''),v_priority,
         case when v_priority is not null then now()+interval '30 seconds' else null end)
  returning id into v_id;
  for item in select * from jsonb_array_elements(p_items) loop
    insert into booking_items(booking_id,category,estimated_qty) values(v_id,item->>'category',item->>'qty');
  end loop;
  insert into notifications(profile_id,title,body)
  values(v_seller,'Booking received','Your pickup booking '||v_booking||' has been received.');
  perform _notify_push('admin',null,'New KABEDWOUL booking',
    trim(p_name)||' booked a pickup in '||coalesce(p_area,'Srinagar')||' ('||v_booking||')'||
    case when v_score>=40 then ' ⚠ Suspicious — check admin panel.' else '' end);
  if v_priority is not null then
    perform _notify_push('collector',v_priority,'New Pickup Request 🔔',
      'Nearest pickup in '||coalesce(p_area,'Srinagar')||' ('||v_booking||'). You have a 30-second head start — open KABEDWOUL and Accept.');
  else
    for v_collector in
      select pr.id from profiles pr join collector_aadhaar ca on ca.collector_id=pr.id and ca.status='approved'
      where pr.role='collector' and pr.collector_status='approved' and pr.is_online
    loop
      perform _notify_push('collector',v_collector,'New Pickup Request 🔔',
        'Pickup in '||coalesce(p_area,'Srinagar')||' ('||v_booking||'). Open KABEDWOUL and Accept to take it.');
    end loop;
  end if;
  return jsonb_build_object('booking_id',v_booking,'customer_id',v_customer,'status','received');
end $$;
revoke all on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) from public;
grant execute on function public.create_booking2(text,text,text,jsonb,text,text,date,text,text,double precision,double precision,text) to anon,authenticated;

-- OTP rate limit
create or replace function public.request_login_otp(p_email text,p_role text)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_otp text; v_profile uuid; v_count int;
begin
  p_email:=lower(trim(p_email));
  select count(*) into v_count from login_otps
   where email=p_email and role=p_role and created_at>now()-interval '15 minutes';
  if v_count>=3 then raise exception 'Too many OTP requests. Please wait 15 minutes and try again.'; end if;
  select count(*) into v_count from login_otps
   where email=p_email and created_at>now()-interval '24 hours';
  if v_count>=10 then raise exception 'Daily OTP limit reached. Please try again tomorrow or contact the admin.'; end if;
  if p_role='collector' then
    select id into v_profile from profiles where lower(email)=p_email and role='collector' and collector_status='approved';
    if v_profile is null then raise exception 'This collector email is not registered. Please contact the admin.'; end if;
  end if;
  v_otp:=lpad((floor(random()*900000)+100000)::int::text,6,'0');
  insert into login_otps(email,role,otp_hash) values(p_email,p_role,crypt(v_otp,gen_salt('bf')));
  perform _send_brevo_email(p_email,'KABEDWOUL login OTP: '||v_otp,
    '<div style="font-family:sans-serif"><h2>KABEDWOUL</h2><p>Your login OTP is:</p><h1 style="letter-spacing:4px">'||v_otp||'</h1><p>This OTP is valid for 10 minutes. Please do not share it with anyone.</p><p>Your Scrap. Our Pickup. A Cleaner Kashmir.</p></div>');
  return jsonb_build_object('sent',true,'email',p_email);
end $$;

-- Admin login lock (return error json so attempt record is not rolled back)
create or replace function public.admin_login(p_password text)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_hash text; v_fails int;
begin
  select count(*) into v_fails from admin_login_attempts
   where success=false and attempted_at>now()-interval '15 minutes';
  if v_fails>=5 then
    return jsonb_build_object('error','Admin login is temporarily locked after repeated wrong passwords. Please wait 15 minutes and try again.');
  end if;
  select value into v_hash from app_settings where key='admin_password_hash';
  if v_hash is null or crypt(p_password,v_hash)<>v_hash then
    insert into admin_login_attempts(success) values(false);
    return jsonb_build_object('error','Wrong admin password');
  end if;
  insert into admin_login_attempts(success) values(true);
  delete from admin_login_attempts where attempted_at<now()-interval '1 day';
  return jsonb_build_object('token',_new_session(null,'admin'),'role','admin');
end $$;

notify pgrst,'reload schema';
