-- KABEDWOUL My Environmental Impact dashboard (2026-12-31)
-- Real data only. Collector weight (KG) is REQUIRED before a pickup can
-- move to payment / completion, so dashboard KG is always weighed data.

alter table public.bookings add column if not exists completed_at timestamptz;
update public.bookings set completed_at = updated_at
 where status = 'completed' and completed_at is null;
alter table public.donations add column if not exists collected_at timestamptz;
update public.donations set collected_at = updated_at
 where status in ('collected','delivered') and collected_at is null;

-- 1) Weight required at payment submission (based on english-emails.sql version)
create or replace function public.collector_submit_payment(p_token text,p_booking_id text,p_items jsonb,p_amount numeric,p_method text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid; item jsonb; v_otp text; v_total numeric := 0; v_email text; v_seller text; v_w numeric;
begin
  v_me := _check_session(p_token,'collector');
  select b.id, s.email, s.name into v_bid, v_email, v_seller
  from bookings b join profiles s on s.id=b.seller_id
  where b.booking_id=p_booking_id and b.collector_id=v_me;
  if v_bid is null then raise exception 'Booking is not assigned to you'; end if;
  if v_email is null or v_email='' then raise exception 'Seller email is missing, OTP cannot be sent'; end if;
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'Please enter the weighed scrap weight in KG';
  end if;
  if coalesce(p_amount,0) <= 0 then raise exception 'Please enter the final amount'; end if;
  for item in select * from jsonb_array_elements(p_items) loop
    v_w := (item->>'actual_weight_kg')::numeric;
    if v_w is null or v_w < 0 or v_w > 100000 then
      raise exception 'Please enter a valid weight in KG for every category';
    end if;
    v_total := v_total + v_w;
  end loop;
  if v_total <= 0 then
    raise exception 'Scrap weight in KG is required — please weigh the scrap and enter the KG before payment';
  end if;
  for item in select * from jsonb_array_elements(p_items) loop
    update booking_items set actual_weight_kg=(item->>'actual_weight_kg')::numeric
    where booking_id=v_bid and category=item->>'category';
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
    'total_weight_kg',v_total,'note','OTP has been sent to the seller email');
end $$;

-- 2) Completion requires weighed KG; stamp completed_at (based on trust.sql)
create or replace function public.collector_verify_otp(p_token text,p_booking_id text,p_otp text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid; v_hash text; v_exp timestamptz; item record;
  v_email text; v_name text; v_amount numeric; v_weight numeric; v_items text; v_method text;
begin
  v_me := _check_session(p_token,'collector');
  select b.id, pay.otp_hash, pay.otp_expires_at, b.total_weight_kg
    into v_bid, v_hash, v_exp, v_weight
  from bookings b join payments pay on pay.booking_id=b.id
  where b.booking_id=p_booking_id and b.collector_id=v_me;
  if v_bid is null then raise exception 'Booking not assigned to you'; end if;
  if coalesce(v_weight,0) <= 0 then
    raise exception 'Scrap weight in KG is required before completing this pickup';
  end if;
  if v_exp < now() then raise exception 'OTP expired, submit payment again'; end if;
  if crypt(p_otp, v_hash) <> v_hash then
    update payments set otp_attempts=otp_attempts+1 where booking_id=v_bid;
    raise exception 'Wrong OTP';
  end if;
  update payments set verified_at=now(), otp_code=null where booking_id=v_bid;
  update bookings set status='completed', completed_at=now(), updated_at=now() where id=v_bid;
  for item in select category, actual_weight_kg from booking_items where booking_id=v_bid loop
    update inventory set quantity_kg=quantity_kg+coalesce(item.actual_weight_kg,0), updated_at=now()
    where category=item.category;
  end loop;
  begin
    select p.email, p.name, b.final_amount, b.total_weight_kg, pay.method
    into v_email, v_name, v_amount, v_weight, v_method
    from bookings b join profiles p on p.id=b.seller_id
    left join payments pay on pay.booking_id=b.id
    where b.id=v_bid;
    select string_agg(category||': '||coalesce(actual_weight_kg,0)||' kg', '<br>')
    into v_items from booking_items where booking_id=v_bid;
    if v_email is not null and length(trim(v_email))>0 then
      perform _send_brevo_email(v_email,
        'KABEDWOUL receipt - Booking '||p_booking_id,
        '<div style="font-family:Arial,sans-serif;max-width:520px;margin:auto">'
        ||'<h2 style="color:#14532D">KABEDWOUL</h2>'
        ||'<p>Assalamualaikum '||coalesce(v_name,'')||',</p>'
        ||'<p>Your scrap pickup is complete. Here is your receipt:</p>'
        ||'<table style="width:100%;border-collapse:collapse">'
        ||'<tr><td style="padding:6px;border:1px solid #ddd">Booking ID</td><td style="padding:6px;border:1px solid #ddd"><b>'||p_booking_id||'</b></td></tr>'
        ||'<tr><td style="padding:6px;border:1px solid #ddd">Scrap</td><td style="padding:6px;border:1px solid #ddd">'||coalesce(v_items,'')||'</td></tr>'
        ||'<tr><td style="padding:6px;border:1px solid #ddd">Total weight</td><td style="padding:6px;border:1px solid #ddd">'||coalesce(v_weight,0)||' kg</td></tr>'
        ||'<tr><td style="padding:6px;border:1px solid #ddd">Amount paid</td><td style="padding:6px;border:1px solid #ddd"><b>Rs '||coalesce(v_amount,0)||'</b> ('||coalesce(v_method,'cash')||')</td></tr>'
        ||'</table>'
        ||'<p>Thank you for choosing KABEDWOUL.</p>'
        ||'<p style="color:#14532D"><b>Your Scrap. Our Pickup. A Cleaner Kashmir.</b></p>'
        ||'<p style="color:#666;font-size:12px">Powered by SULTAN SYNTRIX</p></div>');
    end if;
  exception when others then
    null;
  end;
  return jsonb_build_object('booking_id',p_booking_id,'status','completed');
end $$;

-- 3) Admin cannot mark completed without weighed KG either
create or replace function public.admin_update_status(p_token text,p_booking_id text,p_status text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_w numeric;
begin
  perform _check_session(p_token,'admin');
  if p_status = 'completed' then
    select total_weight_kg into v_w from bookings where booking_id=p_booking_id;
    if coalesce(v_w,0) <= 0 then
      raise exception 'Scrap weight in KG is required before completing this pickup';
    end if;
    update bookings set status=p_status, completed_at=coalesce(completed_at,now()), updated_at=now()
     where booking_id=p_booking_id;
  else
    update bookings set status=p_status, updated_at=now() where booking_id=p_booking_id;
  end if;
  if not found then raise exception 'Booking not found'; end if;
  return jsonb_build_object('booking_id',p_booking_id,'status',p_status);
end $$;

-- 4) Stamp donation collection time
create or replace function public.collector_donation_collected(p_token text, p_donation_id text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid;
begin
  v_me := _check_session(p_token,'collector');
  update donations set status = 'collected', collected_at = coalesce(collected_at, now()), updated_at = now()
  where donation_id = p_donation_id and collector_id = v_me
    and status = 'pickup_scheduled';
  if not found then raise exception 'Donation pickup not assigned to you'; end if;
  perform _notify_push('admin', null, 'Donation collected 🤲',
    'Donation '||p_donation_id||' has been collected.');
  return jsonb_build_object('donation_id', p_donation_id, 'status', 'collected');
end $$;

-- 5) Seller environmental impact (session-authenticated, own data only)
-- Verified referral = referred friend who completed at least one pickup.
-- Donations matched to the seller by mobile (last 10 digits) or email.
create or replace function public.seller_impact(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare
  v_me uuid; v_name text; v_code text; v_mobile text; v_email text;
  v_kg numeric; v_pickups int; v_donations int; v_donation_items int;
  v_joined int; v_verified int; v_hero_at timestamptz;
begin
  v_me := _check_session(p_token,'seller');
  select name, customer_id, mobile, email into v_name, v_code, v_mobile, v_email
    from profiles where id = v_me;

  select coalesce(sum(total_weight_kg),0), count(*) into v_kg, v_pickups
    from bookings where seller_id = v_me and status = 'completed';

  select count(*), coalesce(sum(jsonb_array_length(items)),0)
    into v_donations, v_donation_items
    from donations d
   where d.status in ('collected','delivered')
     and (right(regexp_replace(d.donor_mobile,'\D','','g'),10)
          = right(regexp_replace(coalesce(v_mobile,''),'\D','','g'),10)
       or (v_email is not null and lower(coalesce(d.donor_email,'')) = lower(v_email)));

  select count(*) into v_joined from profiles where referred_by = v_me;

  select count(*) into v_verified from profiles f
   where f.referred_by = v_me
     and exists (select 1 from bookings b where b.seller_id = f.id and b.status='completed');

  if v_verified >= 5 then
    select min(first_done) into v_hero_at from (
      select min(b.completed_at) as first_done
        from profiles f join bookings b on b.seller_id = f.id and b.status='completed'
       where f.referred_by = v_me group by f.id
       order by min(b.completed_at) limit 5
    ) t;
    -- date the 5th friend completed = max of the first five first-completions
    select max(first_done) into v_hero_at from (
      select min(b.completed_at) as first_done
        from profiles f join bookings b on b.seller_id = f.id and b.status='completed'
       where f.referred_by = v_me group by f.id
       order by min(b.completed_at) limit 5
    ) t;
  end if;

  return jsonb_build_object(
    'name', v_name, 'customer_id', v_code, 'referral_code', v_code,
    'total_kg', v_kg, 'completed_pickups', v_pickups,
    'donations', v_donations, 'donation_item_types', v_donation_items,
    'friends_joined', v_joined, 'friends_verified', v_verified,
    'target', 5, 'eco_hero', v_verified >= 5, 'eco_hero_at', v_hero_at,
    'monthly', (select coalesce(jsonb_agg(jsonb_build_object(
        'month', to_char(m,'YYYY-MM'),
        'label', to_char(m,'Mon YYYY'),
        'kg', coalesce((select sum(b.total_weight_kg) from bookings b
                          where b.seller_id=v_me and b.status='completed'
                            and date_trunc('month', coalesce(b.completed_at,b.updated_at)) = m),0),
        'pickups', (select count(*) from bookings b
                      where b.seller_id=v_me and b.status='completed'
                        and date_trunc('month', coalesce(b.completed_at,b.updated_at)) = m)
      ) order by m), '[]'::jsonb)
      from generate_series(date_trunc('month', now()) - interval '5 months',
                           date_trunc('month', now()), interval '1 month') m),
    'activity', (select coalesce(jsonb_agg(a order by a->>'at' desc), '[]'::jsonb) from (
        select jsonb_build_object('kind','pickup','at',coalesce(b.completed_at,b.updated_at),
          'title','Scrap pickup completed',
          'detail', b.booking_id || ' · ' || coalesce(b.total_weight_kg,0) || ' KG recycled'
                    || case when b.final_amount is not null
                            then ' · ₹' || b.final_amount::text || ' paid to you' else '' end) as a
          from bookings b where b.seller_id=v_me and b.status='completed'
        union all
        select jsonb_build_object('kind','donation','at',coalesce(d.collected_at,d.updated_at),
          'title','Donation collected',
          'detail', d.donation_id || ' · ' ||
            (select string_agg(x, ', ') from jsonb_array_elements_text(d.items) x)
            || ' — for deserving families')
          from donations d
         where d.status in ('collected','delivered')
           and (right(regexp_replace(d.donor_mobile,'\D','','g'),10)
                = right(regexp_replace(coalesce(v_mobile,''),'\D','','g'),10)
             or (v_email is not null and lower(coalesce(d.donor_email,'')) = lower(v_email)))
        union all
        select jsonb_build_object('kind','referral','at',min(b.completed_at),
          'title','Friend verified',
          'detail','A friend you invited completed their first pickup')
          from profiles f join bookings b on b.seller_id=f.id and b.status='completed'
         where f.referred_by=v_me group by f.id
        union all
        select jsonb_build_object('kind','achievement','at',v_hero_at,
          'title','ECO HERO ACHIEVEMENT UNLOCKED 🏆',
          'detail','5 verified friends joined KABEDWOUL with your code')
         where v_hero_at is not null
      ) acts)
  );
end $$;
revoke all on function public.seller_impact(text) from public;
grant execute on function public.seller_impact(text) to anon, authenticated;
notify pgrst, 'reload schema';
