select table_name, (select count(*) from public.inventory) as inventory_rows
from information_schema.tables
where table_schema='public' order by table_name;
