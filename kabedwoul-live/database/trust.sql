-- Trust updates: collector name in tracking + email receipt on completion
create or replace function public.get_booking_status(p_booking_id text, p_mobile text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare r jsonb;
begin
  select jsonb_build_object(
    'booking_id',b.booking_id,'status',b.status,'address',b.address,'area',b.area,
    'pickup_date',b.pickup_date,'pickup_slot',b.pickup_slot,
    'total_weight_kg',b.total_weight_kg,'final_amount',b.final_amount,
    'collector_name',c.name,
    'items',(select coalesce(jsonb_agg(jsonb_build_object('category',i.category,'qty',i.estimated_qty,'actual_weight_kg',i.actual_weight_kg)),'[]'::jsonb)
             from booking_items i where i.booking_id=b.id)
  ) into r
  from bookings b join profiles p on p.id=b.seller_id
  left join profiles c on c.id=b.collector_id
  where b.booking_id=p_booking_id and p.mobile=p_mobile;
  if r is null then raise exception 'Booking not found'; end if;
  return r;
end $$;

create or replace function public.collector_verify_otp(p_token text,p_booking_id text,p_otp text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_bid uuid; v_hash text; v_exp timestamptz; item record;
  v_email text; v_name text; v_amount numeric; v_weight numeric; v_items text; v_method text;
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
  -- email receipt to seller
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
notify pgrst, 'reload schema';
