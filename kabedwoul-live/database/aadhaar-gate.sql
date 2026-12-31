-- KABEDWOUL Aadhaar gate (2026-12-31)
-- A collector cannot be assigned any pickup until admin approves their Aadhaar.
-- Existing already-assigned bookings are untouched; this only gates admin_assign.
-- Preserves the push-notification behaviour from push.sql.

create or replace function public.admin_assign(p_token text,p_booking_id text,p_collector_id uuid)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_area text; v_aadhaar_status text;
begin
  perform _check_session(p_token,'admin');
  select ca.status into v_aadhaar_status
    from profiles pr
    left join collector_aadhaar ca on ca.collector_id = pr.id
   where pr.id = p_collector_id and pr.role = 'collector';
  if v_aadhaar_status is distinct from 'approved' then
    raise exception 'Collector Aadhaar verification is not approved yet. Approve Aadhaar before assigning pickups.';
  end if;
  update bookings set collector_id=p_collector_id, status='collector_assigned', updated_at=now()
  where booking_id=p_booking_id returning area into v_area;
  if not found then raise exception 'Booking not found'; end if;
  perform _notify_push('collector', p_collector_id, 'New pickup assigned',
    'Booking '||p_booking_id||' in '||coalesce(v_area,'Srinagar')||' is assigned to you.');
  return jsonb_build_object('booking_id',p_booking_id,'status','collector_assigned');
end $$;

grant execute on function public.admin_assign(text,text,uuid) to anon, authenticated;
notify pgrst, 'reload schema';
