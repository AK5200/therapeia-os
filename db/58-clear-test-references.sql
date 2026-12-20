-- clear the first test scan's rows: every review failed on a request bug, so they must be judged again
delete from public.video_references where week_start = date '2026-12-28' and ugc_ok = false;
select count(*) as left_over from public.video_references;
