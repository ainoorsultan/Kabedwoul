delete from public.payments where booking_id in (select id from bookings where seller_id in (select id from profiles where mobile in ('9000000077','9000000088','9000000099')));
delete from public.bookings where seller_id in (select id from profiles where mobile in ('9000000077','9000000088','9000000099'));
delete from public.notifications where profile_id in (select id from profiles where mobile in ('9000000077','9000000088','9000000099'));
delete from public.app_sessions;
delete from public.profiles where mobile in ('9000000077','9000000088','9000000099');
update public.inventory set quantity_kg=0;
select (select count(*) from bookings) as bookings,(select count(*) from profiles) as profiles,(select coalesce(sum(quantity_kg),0) from inventory) as inventory_kg;
