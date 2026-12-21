-- Talking videos (Dec 2026): she speaks in every video, 2 story / 3 product / 1 trust, talking references, ideas say how we make them ours.
alter table public.video_references add column if not exists has_speech boolean;
-- the full creator card in the same shape as Deep's script doc (hook, setup, payoff, CTA, timeline, filming, pro tip, full script, caption)
alter table public.video_scripts add column if not exists card jsonb;
update public.video_references set has_speech = (length(coalesce(transcript, '')) > 40) where has_speech is null;
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. No ingredient names, studies, numbers or brand in the first 5 seconds.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Talking videos 20 to 30 seconds (35 max). One "what I take and when" list video of up to 60 seconds is allowed per week.
5. The hook wins frame 1 and the point lands by second 10: most of our viewers leave around second 11 to 19, so the setup stays tight.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Every video ends the same way: an engagement question (A / B / C, or one honest question) spoken AND on screen, then a follow line.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.
10. She speaks in every video (to camera or voiceover), at a calm pace of about 2.5 words per second. The words sound like her talking to a friend, not a read-out ad.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
-- the 6 silent ideas for the week of Dec 28 are replaced (none was approved); their references go back to the pool
update public.video_references set status = 'candidate' where id in (select reference_id from public.video_scripts where week_start = date '2026-12-28' and status = 'idea');
delete from public.video_scripts where week_start = date '2026-12-28' and status = 'idea';
delete from public.events where type = 'scripts_planned' and data->>'week_start' = '2026-12-28';
select (select count(*) from public.video_scripts where week_start = date '2026-12-28') as next_week_left,
       (select count(*) filter (where has_speech) || ' talking / ' || count(*) filter (where not has_speech) || ' silent' from public.video_references where ugc_ok) as refs;
