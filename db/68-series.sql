-- Trust Engine series (Dec 2026): fixed weekly series like Deep's doc, episode numbers and pillars, one creator link per week (pack).
alter table public.video_scripts
  add column if not exists series text,
  add column if not exists episode int,
  add column if not exists pillar text;

create table if not exists public.script_weeks (
  client_id uuid not null references public.clients(id) on delete cascade,
  week_start date not null,
  share_token uuid not null default gen_random_uuid() unique,
  created_at timestamptz not null default now(),
  primary key (client_id, week_start)
);
alter table public.script_weeks enable row level security;

create or replace function public.os_script_week_link(p_client uuid, p_week date)
returns uuid language plpgsql security definer set search_path = public as $$
declare t uuid;
begin
  insert into public.script_weeks (client_id, week_start) values (p_client, p_week) on conflict do nothing;
  select share_token into t from public.script_weeks where client_id = p_client and week_start = p_week;
  return t;
end $$;

create or replace function public.scripts_week_for_creator(p_token uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('brand', c.name, 'week_start', w.week_start,
    'scripts', coalesce((select jsonb_agg(to_jsonb(s) - 'client_id' - 'results' - 'review_note' - 'why' - 'plan' - 'facts_used' - 'write_attempts' - 'reference_id' order by s.slot)
                         from public.video_scripts s where s.client_id = w.client_id and s.week_start = w.week_start and s.status in ('ready','filmed','posted')), '[]'::jsonb))
  from public.script_weeks w join public.clients c on c.id = w.client_id
  where w.share_token = p_token
$$;
revoke all on function public.os_script_week_link(uuid, date), public.scripts_week_for_creator(uuid) from public;
grant execute on function public.os_script_week_link(uuid, date), public.scripts_week_for_creator(uuid) to authenticated, anon;
update public.kb_sections set body = $kb$The week follows the Trust Engine series (the format the creator already knows). Same series every week, numbered episodes:
- Mon: The 7-Day Reset (talking to camera). One small habit experiment for the week, told honestly. Usually no product.
- Tue: Things I Stopped Believing (talking to camera). One belief she used to hold, the myth, the truth, what she changed. Usually no product.
- Wed: Kitchen Recipe (hands, with her voiceover). A drink or snack with our product inside. Shot list with one money shot at 60fps; full recipe in the caption.
- Thu: The Honest Supplement Diary (talking to camera). Honest product education: timelines, how and when she takes it, what to expect. Product shown in real use.
- Sat: Kitchen Recipe (hands, with her voiceover). A second recipe, a different product from Wednesday where possible.
- Sun: Wellness Theater (skit). A funny character skit about stress, sleep or wellness trends. She plays every role (outfit, prop or seat change); nobody else appears.
Every video is tagged with one pillar: Skepticism & Proof, Education & Science, Ritual, Identity & Lifestyle, or Founder Story & Community.
She speaks in every video: to camera on Mon, Tue and Thu, in character on Sun, and as her own voiceover on the recipe days.
About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.mix';
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. Never open with the product: no ingredient name, study or brand in the hook or the first 3 seconds. The product appears after attention is locked (second 3 to 8). Specific numbers and named moments (day 5, 3am, 1,000 meals) make hooks stronger.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Talking and skit videos 25 to 35 seconds (the point still lands by second 10). Recipe videos 15 to 30 seconds. One "what I take and when" list video of up to 60 seconds is allowed per week.
5. The hook wins frame 1 and the point lands by second 10: most of our viewers leave around second 11 to 19, so the setup stays tight.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Every video ends the same way: an engagement question (A / B / C, or one honest question) spoken AND on screen, then a follow line.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.
10. She speaks in every video (to camera or voiceover), at a calm pace of about 2.5 words per second. The words sound like her talking to a friend, not a read-out ad.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works. Talking formats first, then recipes and skits:
- supplements i take every day
- my honest review ashwagandha
- ashwagandha experience
- morning routine as a mom
- night routine for better sleep
- storytime mom life
- things i stopped believing
- 7 day challenge sleep
- why am i always tired
- cortisol tips for women
- ashwagandha latte recipe
- healthy mocktail recipe
- sleepy girl mocktail
- honey latte recipe
- wellness skit
- mom stress skit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.scan';
select (select count(*) from public.script_weeks) as weeks, (select left(body, 60) from public.kb_sections where id = 'vid.mix') as mix;
