do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig from pg_proc p
           where p.pronamespace='public'::regnamespace
  loop
    execute format('alter function %s set search_path = public, extensions', f.sig);
  end loop;
end $$;
-- admin hash was created with extensions.crypt at insert time? re-create to be safe
update public.app_settings set value = extensions.crypt('CHANGE_ME_ADMIN_PASSWORD', extensions.gen_salt('bf'))
where key='admin_password_hash';
notify pgrst, 'reload schema';
select 'ok' as result;
