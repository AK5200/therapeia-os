-- Writer test: copies 3 of the planned ideas (reach, trust, product) into the old test week as approved, so the writer can be tested
-- without touching Deep's real ideas for the week of Dec 28. Deleted again after the test (63).
insert into public.video_scripts (client_id, week_start, slot, post_day, kind, format, title, why, reference_id, reference_url, reference_note, hooks, opening_type, plan, product_slug, length_sec, status, review_note)
select client_id, date '2026-12-21', slot, post_day, kind, format, title, why, reference_id, reference_url, reference_note, hooks, opening_type, plan || '{"test": true}'::jsonb, product_slug, length_sec, 'approved', null
from public.video_scripts
where week_start = date '2026-12-28' and status = 'idea'
  and (kind in ('trust', 'product') or title = 'Feeling touched out at 7pm');
select count(*) as test_copies from public.video_scripts where plan->>'test' = 'true';
