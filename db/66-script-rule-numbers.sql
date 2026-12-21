-- Hook rule follows Deep's doc: never open with the product; specific numbers are good.
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. Never open with the product: no ingredient name, study or brand in the hook or the first 3 seconds. The product appears after attention is locked (second 3 to 8). Specific numbers and named moments (day 5, 3am, 1,000 meals) make hooks stronger.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Talking videos 20 to 30 seconds (35 max). One "what I take and when" list video of up to 60 seconds is allowed per week.
5. The hook wins frame 1 and the point lands by second 10: most of our viewers leave around second 11 to 19, so the setup stays tight.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Every video ends the same way: an engagement question (A / B / C, or one honest question) spoken AND on screen, then a follow line.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.
10. She speaks in every video (to camera or voiceover), at a calm pace of about 2.5 words per second. The words sound like her talking to a friend, not a read-out ad.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
select left(body, 120) as starts from public.kb_sections where id = 'vid.script';
