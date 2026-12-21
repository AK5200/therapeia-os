-- Remove everything the refill test made in the old test week (keeps the original sample card), and give its references back.
update public.video_references set status = 'candidate'
 where id in (select reference_id from public.video_scripts where week_start = date '2026-12-21' and created_at > timestamptz '2026-12-21 19:00+00' and reference_id is not null);
delete from public.video_scripts where week_start = date '2026-12-21' and (plan->>'test' = 'true' or created_at > timestamptz '2026-12-21 19:00+00');
delete from public.events where type = 'scripts_planned' and data->>'week_start' = '2026-12-21';
delete from public.events where type = 'scripts_written' and created_at < now() and created_at > timestamptz '2026-12-21 19:00+00';
select (select count(*) from public.video_scripts where week_start = date '2026-12-21') as test_week_rows,
       (select count(*) from public.video_scripts where week_start = date '2026-12-28') as next_week_ideas,
       (select count(*) from public.video_references where status = 'candidate') as candidates;
