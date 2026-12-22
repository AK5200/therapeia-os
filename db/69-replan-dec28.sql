-- Re-plan the week of Dec 28 in the Trust Engine series: remove the 6 old ideas (planned before series existed),
-- put their reference reels back in the pool, and remove the two preview test cards from the week of Dec 21.
with gone as (
  delete from public.video_scripts
  where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and week_start = '2026-12-28' and status in ('idea', 'rejected')
  returning reference_id)
update public.video_references set status = 'candidate'
where id in (select reference_id from gone where reference_id is not null) and status = 'approved';
delete from public.video_scripts where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and plan->>'test' = 'true';
select (select count(*) from public.video_scripts where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and week_start = '2026-12-28') as dec28_left,
       (select count(*) from public.video_references where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and status = 'candidate' and ugc_ok) as refs_in_pool;
