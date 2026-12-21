-- Remove the writer test copies (62) and add one rejected dummy idea in the old test week, so the refill path
-- (Deep rejects an idea -> the planner makes a replacement) can be tested once. 64 removes everything this test makes.
delete from public.video_scripts where plan->>'test' = 'true';
update public.video_references set status = 'approved' where status = 'used' and id in (select reference_id from public.video_scripts where week_start = date '2026-12-28');
insert into public.video_scripts (client_id, week_start, slot, kind, format, title, hooks, plan, status, review_note)
values ('3034c840-dfc2-4c85-b949-bc8d4fd69208', date '2026-12-21', 2, 'reach', 'Test', 'Refill test idea', '["test"]'::jsonb, '{"test": true}'::jsonb, 'rejected', 'Too generic, I want something about the school run');
select (select count(*) from public.video_scripts where week_start = date '2026-12-21') as test_week_rows,
       (select count(*) from public.video_references where status = 'candidate') as candidates_left;
