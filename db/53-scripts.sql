-- UGC video scripts (Dec 2026): weekly batch of 6 script cards for the creator.
-- Flow: idea (Deep approves topic + hook) -> approved -> ready (full card written) -> filmed -> posted. rejected = dropped.
create table if not exists public.video_scripts (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.clients(id) on delete cascade,
  week_start date not null,
  slot smallint not null default 1,
  kind text not null default 'reach' check (kind in ('reach','trust','product')),
  format text,                      -- A invisible load, B why does this happen, C one tiny fix, D do it with me, E tried it for N days
  title text not null,
  why text,                         -- one line: why this idea (own winner / outlier / experiment) with the evidence
  reference_url text,
  reference_note text,              -- what to copy from the reference (seconds, pace), never the words
  hooks jsonb not null default '[]',   -- 3 opening lines; all three get filmed
  shots jsonb not null default '[]',   -- [{t, action, text, vo}]
  length_sec int,
  film_minutes int,
  props text, sound text, voice_note text,
  caption text, tags text,
  product_slug text,
  status text not null default 'idea' check (status in ('idea','approved','ready','filmed','posted','rejected')),
  review_note text,
  share_token uuid not null default gen_random_uuid(),
  post_url text,
  results jsonb,                    -- filled by the weekly results loop: views, skip rate, % viewed, shares, winning hook
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists video_scripts_week on public.video_scripts (client_id, week_start, slot);
create unique index if not exists video_scripts_token on public.video_scripts (share_token);
alter table public.video_scripts enable row level security;
drop policy if exists video_scripts_read on public.video_scripts;
create policy video_scripts_read on public.video_scripts for select using (public.os_role(client_id) is not null);
grant select on public.video_scripts to authenticated, anon;

-- Deep approves or rejects an idea (topic + hook) before the full script is written
create or replace function public.os_script_decide(p_id uuid, p_ok boolean, p_note text default null)
returns public.video_scripts language plpgsql security definer set search_path = public as $$
declare r public.video_scripts;
begin
  select * into r from public.video_scripts where id = p_id for update;
  if r.id is null then raise exception 'Not found'; end if;
  if not public.os_can_edit(r.client_id) then raise exception 'You do not have permission'; end if;
  if r.status <> 'idea' then raise exception 'This idea was already decided'; end if;
  update public.video_scripts set status = case when p_ok then 'approved' else 'rejected' end,
         review_note = nullif(trim(coalesce(p_note, '')), ''), updated_at = now() where id = p_id returning * into r;
  return r;
end $$;

-- mark a ready script as filmed / posted (with the post link)
create or replace function public.os_script_mark(p_id uuid, p_status text, p_url text default null)
returns public.video_scripts language plpgsql security definer set search_path = public as $$
declare r public.video_scripts;
begin
  select * into r from public.video_scripts where id = p_id for update;
  if r.id is null then raise exception 'Not found'; end if;
  if not public.os_can_edit(r.client_id) then raise exception 'You do not have permission'; end if;
  if p_status not in ('ready','filmed','posted') or r.status not in ('ready','filmed','posted') then raise exception 'Not possible for this script'; end if;
  update public.video_scripts set status = p_status, post_url = coalesce(nullif(trim(coalesce(p_url, '')), ''), post_url), updated_at = now() where id = p_id returning * into r;
  return r;
end $$;

-- the creator's page: one script by its private link token (no login); only finished cards
create or replace function public.script_for_creator(p_token uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select to_jsonb(s) - 'client_id' - 'results' - 'review_note' - 'why' || jsonb_build_object('brand', c.name)
  from public.video_scripts s join public.clients c on c.id = s.client_id
  where s.share_token = p_token and s.status in ('ready','filmed','posted')
$$;
revoke all on function public.os_script_decide(uuid, boolean, text), public.os_script_mark(uuid, text, text), public.script_for_creator(uuid) from public;
grant execute on function public.os_script_decide(uuid, boolean, text), public.os_script_mark(uuid, text, text), public.script_for_creator(uuid) to authenticated, anon;

-- first card: the approved sample, so the tab and the creator page have something real to show
insert into public.video_scripts (client_id, week_start, slot, kind, format, title, why, reference_url, reference_note, hooks, shots, length_sec, film_minutes, props, sound, voice_note, caption, tags, status)
select '3034c840-dfc2-4c85-b949-bc8d4fd69208', date '2026-12-21', 1, 'reach', 'A', 'Nobody asks if she''s okay',
  'Outlier format: a 27-second video on a 679-subscriber channel reached 418K views with this exact shape.',
  'https://www.youtube.com/shorts/_d26Ew1en0U', 'Copy the calm pace and the everyday actions in seconds 0 to 10. Do not copy the words.',
  '["Nobody asks the one holding it all together if she''s okay.","You''re not lazy. You''ve been ''on'' since 6am.","Moms don''t get loud when they''re tired. They get quiet."]'::jsonb,
  '[{"t":"0-2s","action":"Folding laundry, not looking at camera","text":"(opening line)","vo":"(opening line)"},
    {"t":"2-5s","action":"Wiping the counter","text":"Remembered the appointment","vo":"She remembered the appointment."},
    {"t":"5-8s","action":"Picking a shoe off the floor","text":"Found the other shoe","vo":"Found the other shoe."},
    {"t":"8-11s","action":"Putting a mug in the microwave","text":"Reheated this twice","vo":"Reheated the same coffee twice."},
    {"t":"11-15s","action":"Sit on the sofa edge, breathe out, look at camera","text":"Still feels like it wasn''t enough","vo":"And still went to bed feeling like she didn''t do enough."},
    {"t":"15-18s","action":"Hold the look","text":"Send this to her.","vo":"(silence)"}]'::jsonb,
  18, 10, 'Laundry, a mug, one shoe', 'Soft music, low', 'Slow and quiet. Record the voice after filming.',
  'For the one who holds it all together. Send it to her.', '#momlife #tiredmom #mentalload', 'ready'
where not exists (select 1 from public.video_scripts where title = 'Nobody asks if she''s okay');

select 'scripts ready' as ok, (select count(*) from public.video_scripts) as scripts;
