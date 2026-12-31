-- Repeated push reminders for unaccepted pickup offers (2026-12-31).
-- Every 3 minutes, online + Aadhaar-approved collectors who have not
-- declined get another urgent push, until the booking is accepted
-- (by anyone), declined by them, or 60 minutes pass since booking.
-- The booking itself never expires/cancels; admin manual assign remains.
create extension if not exists pg_cron;

create table if not exists public.offer_reminders (
  booking_id uuid not null references public.bookings(id) on delete cascade,
  collector_id uuid not null references public.profiles(id) on delete cascade,
  last_sent_at timestamptz not null default now(),
  send_count int not null default 1,
  primary key (booking_id, collector_id)
);
alter table public.offer_reminders enable row level security;
revoke all on public.offer_reminders from anon, authenticated, public;

create or replace function public._send_offer_reminders()
returns void language plpgsql security definer set search_path=public, extensions as $$
declare r record;
begin
  for r in
    select b.id as bid, b.booking_id, b.area, pr.id as collector_id
    from bookings b
    join profiles pr on pr.role='collector' and pr.collector_status='approved' and pr.is_online
    join collector_aadhaar ca on ca.collector_id=pr.id and ca.status='approved'
    where b.collector_id is null
      and b.status in ('received','confirmed')
      and b.created_at < now() - interval '2 minutes'
      and b.created_at > now() - interval '60 minutes'
      and not exists (select 1 from collector_declines d
                      where d.booking_id=b.id and d.collector_id=pr.id)
      and not exists (select 1 from offer_reminders o
                      where o.booking_id=b.id and o.collector_id=pr.id
                        and o.last_sent_at > now() - interval '3 minutes')
  loop
    perform _notify_push('collector', r.collector_id, 'New Pickup Request 🔔',
      'Pickup waiting in '||coalesce(r.area,'Srinagar')||' ('||r.booking_id||'). Tap to open and Accept.');
    insert into offer_reminders(booking_id, collector_id)
    values (r.bid, r.collector_id)
    on conflict (booking_id, collector_id)
    do update set last_sent_at=now(), send_count=offer_reminders.send_count+1;
  end loop;
exception when others then
  return;
end $$;
revoke all on function public._send_offer_reminders() from public, anon, authenticated;

select cron.unschedule(jobid) from cron.job where jobname='kabedwoul-offer-reminders';
select cron.schedule('kabedwoul-offer-reminders', '* * * * *',
                     'select public._send_offer_reminders()');
notify pgrst, 'reload schema';
