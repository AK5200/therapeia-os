-- Fix: 60 wrote the wrong text into three rulebook sections (parsing bug). Rewrite them from kb/video/rules.md.
update public.kb_sections set body = $kb$- 4 reach videos: no product pitch. Relatable moment, "why does this happen", one tiny fix, slow POV, do it with me.
- 1 trust video: an honest answer, a routine, or "what I take and when". Ends with a real question she wants answered in the comments, or a send/save line. No comment-word giveaways ("Comment SLEEP and I'll send you...") until a DM tool sends them automatically, because nobody is there to send them by hand.
- 1 product video: the product in real daily use (night routine, coffee, honey stick in tea, sachet in a smoothie). The product appears after second 5, never as the opening.
- About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.mix';
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. No ingredient names, studies, numbers or brand in the first 5 seconds.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Length 12 to 22 seconds. One 45 to 75 second list video ("what I take and when") is allowed per week.
5. The point lands by second 10. Most viewers leave around second 11 to 19.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Ends on a line worth sending, a reason to save, or one honest question, never on an A/B/C quiz.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.script';
update public.kb_sections set body = $kb$- Instagram first. The same video goes to YouTube Shorts and TikTok without a watermark.
- Title and first caption line: plain and searchable ("Why you wake up at 3am"), not clever.
- 3 to 4 relevant tags. Never unrelated tags (#skincare, #workout).
- Caption: one short line that adds to the video, the send line or question, then the FDA disclaimer when needed.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where id = 'vid.posting';
select id, left(body, 70) as starts from public.kb_sections where id like 'vid.%' order by id;
