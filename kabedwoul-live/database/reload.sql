notify pgrst, 'reload schema';
select proname from pg_proc where pronamespace='public'::regnamespace and proname like 'admin%' or proname like 'collector%' order by proname;
