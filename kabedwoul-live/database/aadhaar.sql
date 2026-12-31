-- KABEDWOUL collector Aadhaar verification (Option 1: number + card photo, admin approves)
-- 2026-12-31. Photo stored as compressed data-URL in a private table:
-- RLS on, no policies, no grants to anon/authenticated. Only SECURITY DEFINER
-- RPCs below (session-checked) can read/write it. Never exposed to sellers/public.

create table if not exists public.collector_aadhaar (
  collector_id uuid primary key references public.profiles(id) on delete cascade,
  aadhaar_number text not null check (aadhaar_number ~ '^[2-9][0-9]{11}$'),
  photo_data text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz
);
alter table public.collector_aadhaar enable row level security;
revoke all on public.collector_aadhaar from anon, authenticated, public;

-- Verhoeff checksum (Aadhaar check digit)
create or replace function public._verhoeff_ok(p_num text)
returns boolean language plpgsql immutable set search_path=public as $$
declare
  d int[][] := array[[0,1,2,3,4,5,6,7,8,9],[1,2,3,4,0,6,7,8,9,5],[2,3,4,0,1,7,8,9,5,6],
                     [3,4,0,1,2,8,9,5,6,7],[4,0,1,2,3,9,5,6,7,8],[5,9,8,7,6,0,4,3,2,1],
                     [6,5,9,8,7,1,0,4,3,2],[7,6,5,9,8,2,1,0,4,3],[8,7,6,5,9,3,2,1,0,4],
                     [9,8,7,6,5,4,3,2,1,0]];
  p int[][] := array[[0,1,2,3,4,5,6,7,8,9],[1,5,7,6,2,8,3,0,9,4],[5,8,0,3,7,9,6,1,4,2],
                     [8,9,1,6,0,4,3,5,2,7],[9,4,5,3,1,2,6,8,7,0],[4,2,8,6,5,7,3,9,0,1],
                     [2,7,9,3,8,0,6,4,1,5],[7,0,4,6,9,1,3,2,5,8]];
  c int := 0; i int; digit int;
begin
  if p_num !~ '^[0-9]{12}$' then return false; end if;
  for i in 0..11 loop
    digit := substr(p_num, 12 - i, 1)::int;
    c := d[c + 1][p[(i % 8) + 1][digit + 1] + 1];
  end loop;
  return c = 0;
end $$;

create or replace function public.collector_submit_aadhaar(p_token text, p_number text, p_photo text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_num text;
begin
  v_me := _check_session(p_token,'collector');
  v_num := regexp_replace(coalesce(p_number,''), '[^0-9]', '', 'g');
  if v_num !~ '^[2-9][0-9]{11}$' then raise exception 'Please enter a valid 12-digit Aadhaar number'; end if;
  if not _verhoeff_ok(v_num) then raise exception 'This Aadhaar number looks incorrect — please check the digits and try again'; end if;
  if p_photo is null or p_photo !~ '^data:image/(jpeg|jpg|png|webp);base64,' then
    raise exception 'Please upload a clear photo of your Aadhaar card';
  end if;
  if length(p_photo) > 1600000 then raise exception 'Photo is too large — please upload a smaller photo'; end if;
  insert into collector_aadhaar(collector_id, aadhaar_number, photo_data, status, submitted_at, reviewed_at)
  values (v_me, v_num, p_photo, 'pending', now(), null)
  on conflict (collector_id) do update
    set aadhaar_number = excluded.aadhaar_number, photo_data = excluded.photo_data,
        status = 'pending', submitted_at = now(), reviewed_at = null;
  return jsonb_build_object('status','pending',
    'masked','XXXX-XXXX-' || right(v_num,4));
end $$;

create or replace function public.collector_aadhaar_status(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v_me uuid; v_row collector_aadhaar%rowtype;
begin
  v_me := _check_session(p_token,'collector');
  select * into v_row from collector_aadhaar where collector_id = v_me;
  if not found then return jsonb_build_object('status','not_submitted'); end if;
  return jsonb_build_object('status', v_row.status,
    'masked','XXXX-XXXX-' || right(v_row.aadhaar_number,4),
    'submitted_at', v_row.submitted_at);
end $$;

-- Admin list: masked numbers only, no photos
create or replace function public.admin_aadhaar_list(p_token text)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
begin
  perform _check_session(p_token,'admin');
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'collector_id', pr.id, 'name', pr.name, 'mobile', pr.mobile,
      'status', coalesce(ca.status,'not_submitted'),
      'masked', case when ca.aadhaar_number is null then null
                     else 'XXXX-XXXX-' || right(ca.aadhaar_number,4) end,
      'submitted_at', ca.submitted_at
    ) order by (ca.status = 'pending') desc nulls last, pr.created_at), '[]'::jsonb)
    from profiles pr left join collector_aadhaar ca on ca.collector_id = pr.id
    where pr.role = 'collector');
end $$;

-- Admin detail: full number + photo, only here
create or replace function public.admin_aadhaar_detail(p_token text, p_collector_id uuid)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
declare v jsonb;
begin
  perform _check_session(p_token,'admin');
  select jsonb_build_object('collector_id', pr.id, 'name', pr.name, 'mobile', pr.mobile,
      'status', ca.status, 'aadhaar_number', ca.aadhaar_number,
      'photo_data', ca.photo_data, 'submitted_at', ca.submitted_at)
    into v
    from profiles pr join collector_aadhaar ca on ca.collector_id = pr.id
    where pr.id = p_collector_id and pr.role = 'collector';
  if v is null then raise exception 'No Aadhaar submission for this collector'; end if;
  return v;
end $$;

create or replace function public.admin_aadhaar_review(p_token text, p_collector_id uuid, p_approve boolean)
returns jsonb language plpgsql security definer set search_path=public, extensions as $$
begin
  perform _check_session(p_token,'admin');
  update collector_aadhaar
     set status = case when p_approve then 'approved' else 'rejected' end,
         reviewed_at = now()
   where collector_id = p_collector_id;
  if not found then raise exception 'No Aadhaar submission for this collector'; end if;
  return jsonb_build_object('collector_id', p_collector_id,
    'status', case when p_approve then 'approved' else 'rejected' end);
end $$;

revoke all on function public._verhoeff_ok(text) from public, anon, authenticated;
grant execute on function public.collector_submit_aadhaar(text,text,text) to anon, authenticated;
grant execute on function public.collector_aadhaar_status(text) to anon, authenticated;
grant execute on function public.admin_aadhaar_list(text) to anon, authenticated;
grant execute on function public.admin_aadhaar_detail(text,uuid) to anon, authenticated;
grant execute on function public.admin_aadhaar_review(text,uuid,boolean) to anon, authenticated;
notify pgrst, 'reload schema';
