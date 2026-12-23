-- Re-plan the week of Dec 28 under the reference-first rules (5 talking + 2 to 3 silent).
-- The six series cards are removed (a copy is kept outside the database) and their reference reels go back in the pool.
update public.video_references set sound = nullif(concat_ws(' · ',
    case when sound::jsonb->>'track' is not null then 'track: ' || (sound::jsonb->>'track') end,
    case when sound::jsonb->>'musicOnly' = 'true' then 'music only' when sound::jsonb->>'music' = 'true' then 'music under speech' end,
    case when jsonb_typeof(sound::jsonb->'mood') = 'array' then 'mood: ' || (select string_agg(x, ', ') from jsonb_array_elements_text(sound::jsonb->'mood') x) end), '')
where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and sound like '{%}';
with gone as (
  delete from public.video_scripts
  where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and week_start = '2026-12-28'
  returning reference_id)
update public.video_references set status = 'candidate'
where id in (select reference_id from gone where reference_id is not null) and status in ('approved', 'used');
select (select count(*) from public.video_scripts where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and week_start = '2026-12-28') as dec28_left,
       (select count(*) from public.video_references where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and status = 'candidate' and ugc_ok and week_start >= '2026-12-07' and speech_type <> 'none') as talking_refs,
       (select count(*) from public.video_references where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and status = 'candidate' and ugc_ok and week_start >= '2026-12-07' and speech_type = 'none') as silent_refs;
