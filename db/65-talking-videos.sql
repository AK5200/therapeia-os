-- Talking videos (Dec 2026): she speaks in every video, 2 story / 3 product / 1 trust, talking references, ideas say how we make them ours.
alter table public.video_references add column if not exists has_speech boolean;
update public.video_references set has_speech = (length(coalesce(transcript, '')) > 40) where has_speech is null;
update public.kb_sections set body = $kb$- She talks in every video: to camera, or as her own voiceover. She is the reason people watch, so silent text-only videos are the exception (at most 1 a week, only after one has worked for us).
- 2 story videos (kind: reach): a relatable moment told in her own words (storytime, "nobody talks about this", the 3am wake up). No product. These bring new people in.
- 3 product videos (kind: product): the product inside her real day while she talks: morning or night routine, "what I take and why", get ready with me, day in my life, coffee or tea moment. The product appears after second 5 and she says in her own words why she uses it. Use a different product each time where possible.
- 1 trust video (kind: trust): an honest answer to camera ("is ashwagandha worth it?", "why I picked this one", "what I wish I knew before trying it"). Ends with a real question for the comments, or a send/save line. No comment-word giveaways until a DM tool sends them automatically.
- About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.mix';
update public.kb_sections set body = $kb$A reference must pass all of these before it is used:
1. UGC style: one real person, filmed on a phone, at home or a normal everyday place. Checked by watching (or a video description), never by numbers alone.
2. She talks: references for product, trust and story videos must have the creator speaking (to camera or voiceover). Silent reels can only lend pace or a text style.
3. Recreatable under vid.filming.
4. In or near our niche: sleep, stress, energy, mom life, routines, supplements, wellness habits.
5. Floor: at least 20K views, account of at least 5K followers whose normal reel gets at least 1K views, at least 1% likes per view, at least 100 sends or saves where shown, posted at least 7 days ago and within the last 90 days.
6. Not driven by a celebrity, giveaway, trending audio, paid boost or brand ad production.
Ranking: views divided by the account's normal views, then sends and saves per view. Mix: about 70% solid winners (3 to 10 times the account's normal, usually 20K to 500K views), about 30% big outliers. If fewer than 8 references pass in a week, lower the view floor to 10K for that week and say so.
What we copy from a reference: the format, pace and structure. Never the words, the person or the exact scenes. Every idea says how we make it ours: what changes, where our product goes, and the key line she says.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.reference';
update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works. Talking formats first:
- supplements i take every day
- what i take for stress
- my honest review ashwagandha
- ashwagandha experience
- shilajit benefits for women
- morning routine as a mom
- night routine for better sleep
- get ready with me mom
- storytime mom life
- things nobody tells you about motherhood
- why am i always tired
- cortisol tips for women
- mom burnout
- my wind down routine
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.scan';
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. No ingredient names, studies, numbers or brand in the first 5 seconds.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Length 12 to 22 seconds. One 45 to 75 second list video ("what I take and when") is allowed per week.
5. The point lands by second 10. Most viewers leave around second 11 to 19.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Ends on a line worth sending, a reason to save, or one honest question, never on an A/B/C quiz.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.
10. She speaks in every video (to camera or voiceover), at a calm pace of about 2.5 words per second. The words sound like her talking to a friend, not a read-out ad.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
-- the 6 silent ideas for the week of Dec 28 are replaced (none was approved); their references go back to the pool
update public.video_references set status = 'candidate' where id in (select reference_id from public.video_scripts where week_start = date '2026-12-28' and status = 'idea');
delete from public.video_scripts where week_start = date '2026-12-28' and status = 'idea';
delete from public.events where type = 'scripts_planned' and data->>'week_start' = '2026-12-28';
select (select count(*) from public.video_scripts where week_start = date '2026-12-28') as next_week_left,
       (select count(*) filter (where has_speech) || ' talking / ' || count(*) filter (where not has_speech) || ' silent' from public.video_references where ugc_ok) as refs;
