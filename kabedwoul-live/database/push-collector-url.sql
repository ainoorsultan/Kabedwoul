-- Push notification tap must land on the right panel (2026-12-31):
-- collector -> /#collector (offers, already logged in), admin -> /#admin,
-- seller -> /#bookings. Previously every push opened '/' (seller/home).
create or replace function public._notify_push(p_role text, p_profile uuid, p_title text, p_body text)
returns void language plpgsql security definer set search_path=public, extensions as $$
declare v_secret text; v_subs jsonb; v_url text;
begin
  v_url := case p_role
             when 'collector' then '/#collector'
             when 'admin' then '/#admin'
             when 'seller' then '/#bookings'
             else '/' end;
  select decrypted_secret into v_secret from vault.decrypted_secrets where name='push_secret';
  if v_secret is null then return; end if;
  select coalesce(jsonb_agg(jsonb_build_object('endpoint',endpoint,'p256dh',p256dh,'auth',auth)),'[]'::jsonb)
  into v_subs from push_subscriptions
  where role=p_role and (p_profile is null or profile_id=p_profile);
  if jsonb_array_length(v_subs)=0 then return; end if;
  perform net.http_post(
    url := 'https://kabedwoul.pages.dev/push',
    headers := jsonb_build_object('Content-Type','application/json','X-Push-Secret',v_secret),
    body := jsonb_build_object('subs',v_subs,'title',p_title,'body',p_body,'url',v_url)
  );
exception when others then
  return;
end $$;
revoke all on function public._notify_push(text,uuid,text,text) from public, anon, authenticated;
notify pgrst, 'reload schema';
