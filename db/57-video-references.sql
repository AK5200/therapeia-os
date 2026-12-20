-- Stage 1 of the weekly video workflow (Dec 2026)
-- 1) watch list: remove duplicate rows (same platform + handle), keep the most recently scanned one; stop new duplicates
delete from public.watch_accounts w using (
  select id, row_number() over (partition by client_id, platform, lower(handle) order by last_scanned desc nulls last, created_at, id) as rn
  from public.watch_accounts) d
where w.id = d.id and d.rn > 1;
create unique index if not exists watch_accounts_one_per_handle on public.watch_accounts (client_id, platform, lower(handle));

-- 2) reference library for the creator's scripts
create table if not exists public.video_references (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.clients(id) on delete cascade,
  week_start date not null,
  platform text not null default 'instagram',
  url text not null,
  shortcode text,
  account text,
  followers bigint,
  account_normal numeric,            -- median views of the account's recent reels
  views bigint, likes bigint, comments bigint, shares bigint,
  duration_sec numeric,
  posted_at timestamptz,
  caption text,
  source text,                       -- keyword | rival_collab
  keyword text,
  multiple numeric,                  -- views / account_normal
  send_rate numeric, like_rate numeric,
  tier text check (tier in ('solid','outlier')),
  score numeric,
  floor_used int,                    -- 20000, or 10000 in a thin week
  transcript text, on_screen_text text, description text,
  ugc_ok boolean, ugc_reason text,
  format_name text, beats jsonb, info_slot text, opening_pattern text, what_to_copy text, filming_notes text,
  status text not null default 'candidate' check (status in ('candidate','rejected','approved','used')),
  created_at timestamptz not null default now(),
  unique (client_id, url)
);
create index if not exists video_references_week on public.video_references (client_id, week_start, status);
alter table public.video_references enable row level security;
drop policy if exists video_references_read on public.video_references;
create policy video_references_read on public.video_references for select using (public.os_role(client_id) is not null);
grant select on public.video_references to authenticated, anon;

-- 3) video rulebook: add the info-slot and scan sections now (KB Sync keeps them in step from the next daily run)
insert into kb_sections (client_id, id, file, title, agents, edit, body, file_md5)
values ('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.audience', 'video/rules.md', 'Who every video is for', '{scripts}'::text[], 'owner', 'One viewer: a tired, overloaded US woman aged 25 to 44, often a mom (channel audience: 66% female, 71% aged 25 to 44, 62% US).
Every video is about her day and how she feels, not about the ingredient. She should think "that''s me" or "I need to send this to her" in the first 2 seconds.', md5('Who every video is for|scripts|owner|One viewer: a tired, overloaded US woman aged 25 to 44, often a mom (channel audience: 66% female, 71% aged 25 to 44, 62% US).
Every video is about her day and how she feels, not about the ingredient. She should think "that''s me" or "I need to send this to her" in the first 2 seconds.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.mix', 'video/rules.md', 'The weekly mix (6 videos)', '{scripts}'::text[], 'owner', '- 4 reach videos: no product pitch. Relatable moment, "why does this happen", one tiny fix, slow POV, do it with me.
- 1 trust video: an honest answer, a routine, or "what I take and when". Ends with a comment-word offer ("Comment SLEEP and I''ll send you my wind-down list").
- 1 product video: the product in real daily use (night routine, coffee, honey stick in tea, sachet in a smoothie). The product appears after second 5, never as the opening.
- About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.', md5('The weekly mix (6 videos)|scripts|owner|- 4 reach videos: no product pitch. Relatable moment, "why does this happen", one tiny fix, slow POV, do it with me.
- 1 trust video: an honest answer, a routine, or "what I take and when". Ends with a comment-word offer ("Comment SLEEP and I''ll send you my wind-down list").
- 1 product video: the product in real daily use (night routine, coffee, honey stick in tea, sachet in a smoothie). The product appears after second 5, never as the opening.
- About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.script', 'video/rules.md', 'Every script must pass these', '{scripts}'::text[], 'owner', '1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. No ingredient names, studies, numbers or brand in the first 5 seconds.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Length 12 to 22 seconds. One 45 to 75 second list video ("what I take and when") is allowed per week.
5. The point lands by second 10. Most viewers leave around second 11 to 19.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Ends on a line worth sending or a comment-word offer, never on an A/B/C quiz.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.', md5('Every script must pass these|scripts|owner|1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. No ingredient names, studies, numbers or brand in the first 5 seconds.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Length 12 to 22 seconds. One 45 to 75 second list video ("what I take and when") is allowed per week.
5. The point lands by second 10. Most viewers leave around second 11 to 19.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Ends on a line worth sending or a comment-word offer, never on an A/B/C quiz.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.filming', 'video/rules.md', 'What the creator can be asked to film', '{scripts}'::text[], 'owner', '- One person only: the creator. No children, partner, friends or strangers on camera.
- At home: kitchen, sofa, bedroom, bathroom, front door, balcony or the street outside. No special locations, travel, rooftops, gyms or shops.
- Household props only: mugs, kettle, laundry, phone, notebook, pots, the products. No costumes, wigs, special effects or bought props.
- Phone on a tripod or handheld, natural daylight. Every video filmable in 30 minutes or less.
- She may talk to camera, film without talking, or record a voiceover.', md5('What the creator can be asked to film|scripts|owner|- One person only: the creator. No children, partner, friends or strangers on camera.
- At home: kitchen, sofa, bedroom, bathroom, front door, balcony or the street outside. No special locations, travel, rooftops, gyms or shops.
- Household props only: mugs, kettle, laundry, phone, notebook, pots, the products. No costumes, wigs, special effects or bought props.
- Phone on a tripod or handheld, natural daylight. Every video filmable in 30 minutes or less.
- She may talk to camera, film without talking, or record a voiceover.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.claims', 'video/rules.md', 'What she may say about the products', '{scripts}'::text[], 'locked', '- Only "supports" and "helps" (structure/function). Never cure, treat, prevent, fix, or a disease or medical condition name.
- Product facts come only from the approved facts library; no invented numbers, studies or results.
- No fake testimonials or "results" she has not had. Her own honest experience only.
- The disclosure (#ad or "gifted") is used when the video is posted on her own account.
- The FDA disclaimer goes in the caption whenever a product benefit is mentioned.', md5('What she may say about the products|scripts|locked|- Only "supports" and "helps" (structure/function). Never cure, treat, prevent, fix, or a disease or medical condition name.
- Product facts come only from the approved facts library; no invented numbers, studies or results.
- No fake testimonials or "results" she has not had. Her own honest experience only.
- The disclosure (#ad or "gifted") is used when the video is posted on her own account.
- The FDA disclaimer goes in the caption whenever a product benefit is mentioned.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.reference', 'video/rules.md', 'What counts as a reference video', '{scripts}'::text[], 'owner', 'A reference must pass all of these before it is used:
1. UGC style: one real person, filmed on a phone, at home or a normal everyday place. Checked by watching (or a video description), never by numbers alone.
2. Recreatable under vid.filming.
3. In or near our niche: sleep, stress, energy, mom life, routines, supplements, wellness habits.
4. Floor: at least 20K views, account of at least 5K followers whose normal reel gets at least 1K views, at least 1% likes per view, at least 100 sends or saves where shown, posted at least 7 days ago and within the last 90 days.
5. Not driven by a celebrity, giveaway, trending audio, paid boost or brand ad production.
Ranking: views divided by the account''s normal views, then sends and saves per view. Mix: about 70% solid winners (3 to 10 times the account''s normal, usually 20K to 500K views), about 30% big outliers. If fewer than 8 references pass in a week, lower the view floor to 10K for that week and say so.
What we copy from a reference: the format, pace and structure. Never the words, the person or the exact scenes.', md5('What counts as a reference video|scripts|owner|A reference must pass all of these before it is used:
1. UGC style: one real person, filmed on a phone, at home or a normal everyday place. Checked by watching (or a video description), never by numbers alone.
2. Recreatable under vid.filming.
3. In or near our niche: sleep, stress, energy, mom life, routines, supplements, wellness habits.
4. Floor: at least 20K views, account of at least 5K followers whose normal reel gets at least 1K views, at least 1% likes per view, at least 100 sends or saves where shown, posted at least 7 days ago and within the last 90 days.
5. Not driven by a celebrity, giveaway, trending audio, paid boost or brand ad production.
Ranking: views divided by the account''s normal views, then sends and saves per view. Mix: about 70% solid winners (3 to 10 times the account''s normal, usually 20K to 500K views), about 30% big outliers. If fewer than 8 references pass in a week, lower the view floor to 10K for that week and say so.
What we copy from a reference: the format, pace and structure. Never the words, the person or the exact scenes.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.posting', 'video/rules.md', 'How videos are posted', '{scripts}'::text[], 'owner', '- Instagram first. The same video goes to YouTube Shorts and TikTok without a watermark.
- Title and first caption line: plain and searchable ("Why you wake up at 3am"), not clever.
- 3 to 4 relevant tags. Never unrelated tags (#skincare, #workout).
- Caption: one short line that adds to the video, the send line or comment word, then the FDA disclaimer when needed.', md5('How videos are posted|scripts|owner|- Instagram first. The same video goes to YouTube Shorts and TikTok without a watermark.
- Title and first caption line: plain and searchable ("Why you wake up at 3am"), not clever.
- 3 to 4 relevant tags. Never unrelated tags (#skincare, #workout).
- Caption: one short line that adds to the video, the send line or comment word, then the FDA disclaimer when needed.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.score', 'video/rules.md', 'Weekly scoreboard and what to do with it', '{scripts}'::text[], 'owner', 'Targets for the first 4 weeks (starting point in brackets):
- Instagram skip rate under 40% (46 to 94%)
- YouTube average % viewed above 70% (44%)
- Sends per view above 0.5% (0 to 0.07%)
- At least one video above 10K views (best so far 1.7K)
Rules: a format that beats target twice is doubled the next week. A format that misses twice is dropped. A winning opening line is reused as a template. Results are judged at 7 days after posting.', md5('Weekly scoreboard and what to do with it|scripts|owner|Targets for the first 4 weeks (starting point in brackets):
- Instagram skip rate under 40% (46 to 94%)
- YouTube average % viewed above 70% (44%)
- Sends per view above 0.5% (0 to 0.07%)
- At least one video above 10K views (best so far 1.7K)
Rules: a format that beats target twice is doubled the next week. A format that misses twice is dropped. A winning opening line is reused as a template. Results are judged at 7 days after posting.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.info', 'video/rules.md', 'Info slots (news and facts inside winning formats)', '{scripts}'::text[], 'owner', 'A winning reference gives us the format; our info bank gives the content. When a reference has an "info slot" (a moment where the creator shares a fact, a headline or a surprising finding), we keep the format and swap in our own info.
Where the info comes from, in this order:
1. The approved facts library (verified, always safe).
2. News items from the last 14 days that Deep saved as info, or that passed the news gate, after the claim is checked against a second trusted source.
3. Our own winning topics.
Rules: structure/function wording only, no disease claims; no news about other brands or products; the source goes in the caption ("via [outlet]"); each fact is used once per 30 days; a news risk alert blocks any script on that topic.', md5('Info slots (news and facts inside winning formats)|scripts|owner|A winning reference gives us the format; our info bank gives the content. When a reference has an "info slot" (a moment where the creator shares a fact, a headline or a surprising finding), we keep the format and swap in our own info.
Where the info comes from, in this order:
1. The approved facts library (verified, always safe).
2. News items from the last 14 days that Deep saved as info, or that passed the news gate, after the claim is checked against a second trusted source.
3. Our own winning topics.
Rules: structure/function wording only, no disease claims; no news about other brands or products; the source goes in the caption ("via [outlet]"); each fact is used once per 30 days; a news risk alert blocks any script on that topic.')),
('3034c840-dfc2-4c85-b949-bc8d4fd69208'::uuid, 'vid.scan', 'video/rules.md', 'What the weekly reference scan searches', '{scripts}'::text[], 'owner', 'Instagram keyword searches (reels), changed as we learn what works:
- tired mom
- mom burnout
- mental load
- cortisol tips
- nervous system reset
- night routine
- morning routine
- supplement routine
- what i take daily
- sleep tips
- slow living
- ashwagandha
- shilajit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.', md5('What the weekly reference scan searches|scripts|owner|Instagram keyword searches (reels), changed as we learn what works:
- tired mom
- mom burnout
- mental load
- cortisol tips
- nervous system reset
- night routine
- morning routine
- supplement routine
- what i take daily
- sleep tips
- slow living
- ashwagandha
- shilajit
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.'))
on conflict (client_id, id) do update set file = excluded.file, title = excluded.title, agents = excluded.agents, edit = excluded.edit, body = excluded.body, file_md5 = excluded.file_md5;

select 'stage 1 ready' as ok,
  (select count(*) from public.watch_accounts) as watch_accounts,
  (select count(*) from kb_sections where file = 'video/rules.md') as rule_sections;
