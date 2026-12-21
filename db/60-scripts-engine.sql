-- Scripts engine (Dec 2026): planner + writer columns, creator page hides internal fields, no comment-word giveaways yet.
alter table public.video_scripts
  add column if not exists reference_id uuid references public.video_references(id) on delete set null,
  add column if not exists post_day text,
  add column if not exists opening_type text,
  add column if not exists plan jsonb,
  add column if not exists facts_used uuid[] not null default '{}',
  add column if not exists write_attempts int not null default 0,
  add column if not exists written_at timestamptz;

create or replace function public.script_for_creator(p_token uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select to_jsonb(s) - 'client_id' - 'results' - 'review_note' - 'why' - 'plan' - 'facts_used' - 'write_attempts' - 'reference_id' || jsonb_build_object('brand', c.name)
  from public.video_scripts s join public.clients c on c.id = s.client_id
  where s.share_token = p_token and s.status in ('ready','filmed','posted')
$$;

update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works:
- tired mom
- mom burnout
- mental load
- day in my life as a mom
- my night routine
- my morning routine
- my wind down routine
- things that helped my cortisol
- why am i always tired
- 3am wake up
- nervous system reset
- supplements i actually take
- ashwagandha
- shilajit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.mix';
update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works:
- tired mom
- mom burnout
- mental load
- day in my life as a mom
- my night routine
- my morning routine
- my wind down routine
- things that helped my cortisol
- why am i always tired
- 3am wake up
- nervous system reset
- supplements i actually take
- ashwagandha
- shilajit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works:
- tired mom
- mom burnout
- mental load
- day in my life as a mom
- my night routine
- my morning routine
- my wind down routine
- things that helped my cortisol
- why am i always tired
- 3am wake up
- nervous system reset
- supplements i actually take
- ashwagandha
- shilajit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.posting';

-- reels the first quick screen dropped by mistake (screen call failed, or "not about supplements") get another look next scan
delete from public.video_references where ugc_reason like 'Screened out from the cover and caption: screen failed%'
   or (ugc_reason like 'Screened out from the cover and caption:%' and ugc_reason ilike '%supplement%');

select (select count(*) from public.video_references where status = 'candidate') as candidates,
       (select left(body, 80) from public.kb_sections where id = 'vid.mix') as mix;
