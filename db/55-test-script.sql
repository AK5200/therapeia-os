-- test script card #2: built from a verified UGC outlier (one woman, at home, no talking, one line of text)
insert into public.video_scripts (client_id, week_start, slot, kind, format, title, why, reference_url, reference_note, hooks, shots, length_sec, film_minutes, props, sound, voice_note, caption, tags, status)
values ('3034c840-dfc2-4c85-b949-bc8d4fd69208', date '2026-12-21', 1, 'reach', 'F', 'POV: you finally slowed down',
  'Verified UGC outlier: @alenawinternaturalhealth (173K followers) got 36.7M plays on a 13-second reel, about 210 times her follower count. One woman, slow everyday moments, one line of text, calm music, nobody talking.',
  'https://www.instagram.com/reel/C9_wYc4pyTr/',
  'Copy the slow pace: one simple action per clip, about 2 seconds each, moving slower than normal. Copy the single line of text at the top. Do not copy her words or her cafe scene.',
  '["POV: you stopped rushing and your whole body noticed","You don''t need a new routine. Just do the one you have slower.","The cheapest calm there is: doing normal things slowly"]'::jsonb,
  '[{"t":"0-3s","action":"Pour tea or coffee slowly into a mug, by the kitchen window. Steam in the light if you can.","text":"(opening line, stays up until 6s)","vo":"none"},
    {"t":"3-5s","action":"Rinse a cup slowly at the sink. Hands only is fine.","text":"(opening line)","vo":"none"},
    {"t":"5-7s","action":"Brush your teeth slowly, looking out of a window or away from the camera","text":"(opening line ends)","vo":"none"},
    {"t":"7-9s","action":"Open the front door or balcony door and step out. Slow, no phone in hand.","text":"","vo":"none"},
    {"t":"9-11s","action":"Stir a pot on the stove slowly","text":"","vo":"none"},
    {"t":"11-13s","action":"Sit down with the mug, both hands around it, close your eyes and breathe out","text":"","vo":"none"},
    {"t":"13-15s","action":"Hold that moment, small smile, do not look at camera","text":"Send this to someone who is always rushing","vo":"none"}]'::jsonb,
  15, 20, 'Mug, kettle or coffee, toothbrush, a pot on the stove. Comfy clothes with no logos.',
  'Calm, soft music from the Instagram audio library. No talking at all.',
  'No voice. Film every clip in normal speed and move slowly on purpose. Natural daylight; film the morning clips before noon.',
  'Slowing down is not lazy. It is the reset your body keeps asking for. Send this to someone who is always rushing.',
  '#slowliving #nervoussystem #momlife #stressrelief', 'ready');
select 'test card ready' as ok, (select share_token from public.video_scripts where title = 'POV: you finally slowed down' limit 1) as token;
