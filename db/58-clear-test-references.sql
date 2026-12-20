-- clear the first test scan's rows: every review failed on a request bug, so they must be judged again
delete from public.video_references where created_at < now() and ugc_ok = false and ugc_reason like 'The AI review failed%' or (ugc_ok = false and ugc_reason like 'Could not see%');
select count(*) as left_over from public.video_references;
