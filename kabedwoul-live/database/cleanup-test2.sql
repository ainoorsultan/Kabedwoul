select booking_id, status, (select mobile from profiles where id=bookings.seller_id) as seller_mobile from bookings;
delete from public.bookings where seller_id in (select id from profiles where mobile in ('9000000077','9000000088','9000000099'));
delete from public.notifications where profile_id in (select id from profiles where mobile in ('9000000077','9000000088','9000000099'));
delete from public.app_sessions;
delete from public.profiles where mobile in ('9000000077','9000000088','9000000099');
update public.inventory set quantity_kg=0;
select (select count(*) from bookings) as bookings,(select count(*) from profiles) as profiles,(select sum(quantity_kg) from inventory) as inventory_kg;
