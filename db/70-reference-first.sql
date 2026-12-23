-- Reference-first scripts: 5 talking + 2 to 3 silent videos; silent references stay silent; references are typed by who really talks.
alter table public.video_references add column if not exists speech_type text, add column if not exists sound text;
update public.video_references set speech_type = case when account in ('mycorporatebestie','livingwell_w_felicia','mycozy_forest') then 'voiceover' else 'none' end, has_speech = account in ('mycorporatebestie','livingwell_w_felicia','mycozy_forest') where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and speech_type is null and ugc_ok;
update public.kb_sections set title = 'The weekly mix (5 talking + 2 to 3 silent)', body = $kb$The week is 7 or 8 videos, and every one is built from one real reference reel (reference first):
- 5 talking videos, posted Mon, Tue, Thu, Fri and Sun. She speaks the whole way, to camera or narrating, the same way the reference does.
- 2 silent videos, posted Wed and Sat: music and on-screen text only, no talking and no voiceover. A third silent video (bonus, any day) is added only when a spare strong silent reference exists.
- A silent reference stays silent in our version. We never add a voiceover to it: the music and the text are part of why that reel worked.
- The reference decides the video. We keep its format, beat order, length and delivery, and say exactly how we do it: what she shows in each part, which product, what she does with it and at which second.
- Our product is used inside the routine the video already shows (the honey stick squeezed into her morning tea, two gummies next to her coffee, the shilajit sachet snapped into warm water). At least 5 videos a week use a product; at most 2 are story videos with no product. Different products across the week.
- Where an idea naturally fits a series the creator knows (The 7-Day Reset, Things I Stopped Believing, Kitchen Recipe, The Honest Supplement Diary, Wellness Theater) it carries that name and an episode number. A series is never forced.
- Every video is tagged with one pillar: Skepticism & Proof, Education & Science, Ritual, Identity & Lifestyle, or Founder Story & Community.
About 70% of the week uses formats that already worked for us or for solid references; about 30% tries something new.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id = 'vid.mix';
update public.kb_sections set body = $kb$1. Opening: names a feeling or moment in plain words, 10 words or fewer, on screen from the first frame.
2. Never open with the product: no ingredient name, study or brand in the hook or the first 3 seconds. The product appears after attention is locked (second 3 to 8). Specific numbers and named moments (day 5, 3am, 1,000 meals) make hooks stronger.
3. One idea per video. Never stack myth, truth, task and question in one video.
4. Talking videos 20 to 35 seconds (the point still lands by second 10). Silent videos follow the reference's length, usually 6 to 30 seconds. One "what I take and when" list video of up to 60 seconds is allowed per week.
5. The hook wins frame 1 and the point lands by second 10: most of our viewers leave around second 11 to 19, so the setup stays tight.
6. Written for her life: specific moments (3am, the reheated coffee, the school run) beat general statements.
7. Every video ends the same way: an engagement question (A / B / C, or one honest question), then a follow line. Talking videos: spoken AND on screen. Silent videos: on screen in the last shot and in the caption.
8. Words: short, spoken, friendly. If a line sounds like an ad, rewrite it the way she would say it to a friend.
9. Three opening lines per video: the chosen one plus two backups. Text openings need no extra filming; spoken openings are filmed as 2-second takes.
10. Talking videos: she speaks the whole way at a calm pace of about 2.5 words per second, like talking to a friend, not a read-out ad. Silent videos: no talking and no voiceover; the on-screen text and the sound carry them.
11. The creator never has to work anything out. Every card shows the reference beat by beat next to exactly what she does in ours, which product appears, at which second and what she does with it, then the full timed script. She only reads and records.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id = 'vid.script';
update public.kb_sections set body = $kb$A reference must pass all of these before it is used:
1. UGC style: one real person, filmed on a phone, at home or a normal everyday place. Checked by watching (or a video description), never by numbers alone.
2. Type: every reference is marked talking (she speaks to camera or narrates) or silent (music and on-screen text only). Song lyrics or a borrowed audio clip do not count as talking. Talking videos are built from talking references and silent videos from silent references.
3. Recreatable under vid.filming.
4. In or near our niche: sleep, stress, energy, mom life, routines, supplements, wellness habits.
5. Floor: at least 20K views, account of at least 5K followers whose normal reel gets at least 1K views, at least 1% likes per view, at least 100 sends or saves where shown, posted at least 7 days ago and within the last 90 days.
6. Not driven by a celebrity, giveaway, trending audio, paid boost or brand ad production.
Ranking: views divided by the account's normal views, then sends and saves per view. Mix: about 70% solid winners (3 to 10 times the account's normal, usually 20K to 500K views), about 30% big outliers. If fewer than 8 references pass in a week, lower the view floor to 10K for that week and say so.
Numbers: a reference does not need 100K views. A solid winner (a few times the account's normal, with real likes and sends) counts as much as a huge outlier; relevance to our audience and products comes first.
What we copy from a reference: the format, pace and structure. Never the words, the person or the exact scenes. Every idea says how we make it ours: what changes, where our product goes, and the key line she says.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id = 'vid.reference';
update public.kb_sections set body = $kb$Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works. Most are chosen to find creators who talk (reviews, storytimes, narrated routines); a few find silent routine and relatable-moment reels:
- supplements i take every day
- my honest review ashwagandha
- ashwagandha experience
- shilajit review
- what i take for stress as a mom
- morning routine as a mom
- night routine for better sleep
- storytime mom life
- get ready with me mom chat
- things i stopped doing for my cortisol
- why am i always tired
- cortisol tips for women
- mom burnout
- realistic day in my life mom
- sleepy girl mocktail
- 3am wake up
Also scanned: the creator collab reels of the brands on the Rivals watch list (direct, adjacent and inspiration tiers).
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.$kb$, version = version + 1, updated_at = now(), updated_by = 'claude' where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id = 'vid.scan';
select id, version, length(body) as chars from public.kb_sections where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id in ('vid.mix','vid.script','vid.reference','vid.scan') order by id;
