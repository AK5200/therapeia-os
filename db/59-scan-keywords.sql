-- scan keywords rewritten in creator language (fewer aesthetic montages); re-judge reels whose review was cut off
update kb_sections set body = 'Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works:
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
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.', file_md5 = md5('What the weekly reference scan searches|scripts|owner|Instagram keyword searches (reels), written the way creators caption their own videos, changed as we learn what works:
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
Platform: Instagram first. YouTube Shorts and TikTok are added once the Instagram scan is proven.') where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and id = 'vid.scan';
delete from public.video_references where ugc_reason like 'The AI review failed%';
select (select count(*) from public.video_references) as refs_left;
