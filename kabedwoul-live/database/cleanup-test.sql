delete from public.bookings where booking_id='KWB61ED4DA4';
delete from public.notifications where body like '%KWB61ED4DA4%';
delete from public.profiles where mobile='9000000099';
select (select count(*) from public.bookings) as bookings, (select count(*) from public.profiles) as profiles;
