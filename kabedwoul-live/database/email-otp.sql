-- Email OTP via Brevo (interim until WhatsApp OTP)
create extension if not exists pg_net;
create extension if not exists supabase_vault;

create table if not exists public.login_otps (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  role text not null check (role in ('seller','collector')),
  otp_hash text not null,
  expires_at timestamptz not null default now() + interval '10 minutes',
  attempts int not null default 0,
  used_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.login_otps enable row level security;

insert into public.app_settings(key,value) values ('sender_email','ainoorsultan11@gmail.com')
on conflict (key) do update set value=excluded.value;

create or replace function public._send_brevo_email(p_to text, p_subject text, p_html text)
returns void language plpgsql security definer set search_path=public, extensions as $$
declare v_key text; v_sender text;
begin
  select decrypted_secret into v_key from vault.decrypted_secrets where name='brevo_api_key';
  select value into v_sender from app_settings where key='sender_email';
  if v_key is null then raise exception 'Email service not configured yet'; end if;
  perform net.http_post(
    url := 'https://api.brevo.com/v3/smtp/email',
    headers := jsonb_build_object('api-key', v_key, 'Content-Type','application/json','Accept','application/json'),
    body := jsonb_build_object(
      'sender', jsonb_build_object('name','KABEDWOUL','email',v_sender),
      'to', jsonb_build_array(jsonb_build_object('email',p_to)),
      'subject', p_subject,
      'htmlContent', p_html)
  );
end $$;
revoke all on function public._send_brevo_email(text,text,text) from public, anon, authenticated;

create or replace function public.request_login_otp(p_email text, p_role text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_otp text; v_profile uuid;
begin
  p_email := lower(trim(p_email));
  if p_role='collector' then
    select id into v_profile from profiles where lower(email)=p_email and role='collector' and collector_status='approved';
    if v_profile is null then raise exception 'Collector email not registered. Admin se contact karo.'; end if;
  end if;
  v_otp := lpad((floor(random()*900000)+100000)::int::text,6,'0');
  insert into login_otps(email,role,otp_hash) values (p_email,p_role,crypt(v_otp,gen_salt('bf')));
  perform _send_brevo_email(p_email,'KABEDWOUL login OTP: '||v_otp,
    '<div style="font-family:sans-serif"><h2>KABEDWOUL</h2><p>Assalamualaikum! Aapka login OTP hai:</p><h1 style="letter-spacing:4px">'||v_otp||'</h1><p>Ye OTP 10 minute ke liye valid hai. Kisi ke saath share mat karo.</p></div>');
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
  if v_row.id is null then raise exception 'OTP expired, dobara bhejo'; end if;
  if crypt(p_otp, v_row.otp_hash) <> v_row.otp_hash then
    update login_otps set attempts=attempts+1 where id=v_row.id;
    raise exception 'Wrong OTP';
  end if;
  update login_otps set used_at=now() where id=v_row.id;
  if p_role='collector' then
    select id,name into v_profile,v_name from profiles
    where lower(email)=p_email and role='collector' and collector_status='approved';
    if v_profile is null then raise exception 'Collector not approved'; end if;
  else
    select id,name into v_profile,v_name from profiles where lower(email)=p_email and role='seller';
    if v_profile is null then
      if p_mobile is not null then
        select id,name into v_profile,v_name from profiles where mobile=p_mobile and role='seller';
      end if;
      if v_profile is null then
        if p_name is null or p_mobile is null then
          raise exception 'New seller: name aur mobile chahiye';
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

create or replace function public.seller_my_bookings(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'seller');
  return jsonb_build_object('bookings',(select coalesce(jsonb_agg(jsonb_build_object(
      'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
      'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,'final_amount',b.final_amount,
      'total_weight_kg',b.total_weight_kg,
      'payment_otp',case when b.status='payment_verification_pending' then pay.otp_code else null end,
      'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb) from booking_items i where i.booking_id=b.id)
    ) order by b.created_at desc),'[]'::jsonb)
    from bookings b left join payments pay on pay.booking_id=b.id where b.seller_id=v_me));
end $$;

-- payment OTP now emailed to seller
create or replace function public.collector_submit_payment(p_token text,p_booking_id text,p_items jsonb,p_amount numeric,p_method text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid; item jsonb; v_otp text; v_total numeric := 0; v_email text; v_seller text;
begin
  v_me := _check_session(p_token,'collector');
  select b.id, s.email, s.name into v_bid, v_email, v_seller
  from bookings b join profiles s on s.id=b.seller_id
  where b.booking_id=p_booking_id and b.collector_id=v_me;
  if v_bid is null then raise exception 'Booking not assigned to you'; end if;
  if v_email is null or v_email='' then raise exception 'Seller ka email nahi hai, OTP nahi ja sakta'; end if;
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
    '<div style="font-family:sans-serif"><h2>KABEDWOUL</h2><p>Assalamualaikum '||v_seller||'! Aapke scrap ka wazan '||v_total||' kg aur payment Rs '||p_amount||' ('||p_method||') hai.</p><p>Payment confirm karne ke liye collector ko ye OTP batao:</p><h1 style="letter-spacing:4px">'||v_otp||'</h1><p>OTP sirf tab batao jab payment mil jaye. Ye 15 minute valid hai.</p></div>');
  return jsonb_build_object('booking_id',p_booking_id,'status','payment_verification_pending',
    'note','OTP seller ke email par bhej diya gaya hai');
end $$;

-- admin creates collector with email too
create or replace function public.admin_create_collector2(p_token text,p_name text,p_mobile text,p_email text,p_pin text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_id uuid;
begin
  perform _check_session(p_token,'admin');
  insert into profiles(customer_id,role,name,mobile,email,collector_status,pin_hash)
  values ('KWC'||upper(substr(md5(random()::text),1,6)),'collector',trim(p_name),p_mobile,lower(trim(p_email)),'approved',crypt(p_pin,gen_salt('bf')))
  on conflict (mobile) do update set name=excluded.name, email=excluded.email, role='collector',
    collector_status='approved', pin_hash=excluded.pin_hash
  returning id into v_id;
  return jsonb_build_object('id',v_id,'name',p_name,'mobile',p_mobile,'email',p_email);
end $$;

do $$
declare f text;
begin
  foreach f in array array[
    'request_login_otp(text,text)','verify_login_otp(text,text,text,text,text)',
    'seller_my_bookings(text)','admin_create_collector2(text,text,text,text,text)']
  loop
    execute format('revoke all on function public.%s from public', f);
    execute format('grant execute on function public.%s to anon, authenticated', f);
  end loop;
end $$;
notify pgrst, 'reload schema';
