-- Preview: copy 2 of next week's ideas (a product and the trust video) into the old test week as approved, so the writer
-- can show the new doc-style card. Deep's real ideas stay untouched. Removed after review.
insert into public.video_scripts (client_id, week_start, slot, post_day, kind, format, title, why, reference_id, reference_url, reference_note, hooks, opening_type, plan, product_slug, length_sec, status)
select client_id, date '2026-12-21', slot, post_day, kind, format, title, why, reference_id, reference_url, reference_note, hooks, opening_type, plan || '{"test": true}'::jsonb, product_slug, length_sec, 'approved'
from public.video_scripts
where week_start = date '2026-12-28' and status = 'idea' and (kind = 'trust' or title = 'What I drink at 2pm instead of coffee');
select count(*) as preview_copies from public.video_scripts where plan->>'test' = 'true';
