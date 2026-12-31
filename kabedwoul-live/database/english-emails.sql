-- Full English emails and error messages
create or replace function public.request_login_otp(p_email text, p_role text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_otp text; v_profile uuid;
begin
  p_email := lower(trim(p_email));
  if p_role='collector' then
    select id into v_profile from profiles where lower(email)=p_email and role='collector' and collector_status='approved';
    if v_profile is null then raise exception 'This collector email is not registered. Please contact the admin.'; end if;
  end if;
  v_otp := lpad((floor(random()*900000)+100000)::int::text,6,'0');
  insert into login_otps(email,role,otp_hash) values (p_email,p_role,crypt(v_otp,gen_salt('bf')));
  perform _send_brevo_email(p_email,'KABEDWOUL login OTP: '||v_otp,
    '<div style="font-family:sans-serif"><h2>KABEDWOUL</h2><p>Your login OTP is:</p><h1 style="letter-spacing:4px">'||v_otp||'</h1><p>This OTP is valid for 10 minutes. Please do not share it with anyone.</p><p>Your Scrap. Our Pickup. A Cleaner Kashmir.</p></div>');
  return jsonb_build_object('sent',true,'email',p_email);
end $$;

create or replace function public.verify_login_otp(p_email text, p_role text, p_otp text, p_name text default null, p_mobile text default null)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_row login_otps%rowtype; v_profile uuid; v_name text;
begin
  p_email := lower(trim(p_email));
  select * into v_row from login_otps
  where email=p_email and role=p_role and used_at is null and expires_at>now()
  order by created_at desc limit 1;
  if v_row.id is null then raise exception 'OTP expired. Please request a new one.'; end if;
  if crypt(p_otp, v_row.otp_hash) <> v_row.otp_hash then
    update login_otps set attempts=attempts+1 where id=v_row.id;
    raise exception 'Incorrect OTP';
  end if;
  update login_otps set used_at=now() where id=v_row.id;
  if p_role='collector' then
    select id,name into v_profile,v_name from profiles
    where lower(email)=p_email and role='collector' and collector_status='approved';
    if v_profile is null then raise exception 'Collector account is not approved'; end if;
  else
    select id,name into v_profile,v_name from profiles where lower(email)=p_email and role='seller';
    if v_profile is null then
      if p_mobile is not null then
        select id,name into v_profile,v_name from profiles where mobile=p_mobile and role='seller';
      end if;
      if v_profile is null then
        if p_name is null or p_mobile is null then
          raise exception 'New seller: name and mobile number are required';
        end if;
        insert into profiles(customer_id,role,name,mobile,email)
        values ('KW'||upper(substr(md5(random()::text),1,6)),'seller',trim(p_name),p_mobile,p_email)
        returning id,name into v_profile,v_name;
      else
        update profiles set email=p_email where id=v_profile;
      end if;
    end if;
  end if;
  return jsonb_build_object('token',_new_session(v_profile,p_role),'role',p_role,'name',v_name);
end $$;

create or replace function public.collector_submit_payment(p_token text,p_booking_id text,p_items jsonb,p_amount numeric,p_method text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid; item jsonb; v_otp text; v_total numeric := 0; v_email text; v_seller text;
begin
  v_me := _check_session(p_token,'collector');
  select b.id, s.email, s.name into v_bid, v_email, v_seller
  from bookings b join profiles s on s.id=b.seller_id
  where b.booking_id=p_booking_id and b.collector_id=v_me;
  if v_bid is null then raise exception 'Booking is not assigned to you'; end if;
  if v_email is null or v_email='' then raise exception 'Seller email is missing, OTP cannot be sent'; end if;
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
  perform _send_brevo_email(v_email,'KABEDWOUL payment OTP: '||v_otp,
    '<div style="font-family:sans-serif"><h2>KABEDWOUL</h2><p>Hello '||v_seller||', your scrap weighs '||v_total||' kg and your payment is Rs '||p_amount||' ('||p_method||').</p><p>Please share this OTP with the collector to confirm your payment:</p><h1 style="letter-spacing:4px">'||v_otp||'</h1><p>Share the OTP only after you receive the payment. It is valid for 15 minutes.</p></div>');
  return jsonb_build_object('booking_id',p_booking_id,'status','payment_verification_pending',
    'note','OTP has been sent to the seller email');
end $$;
notify pgrst, 'reload schema';
