-- 73: Deep's three routes (29 Dec 2026). Each script idea records its route (formula) and the one rotating item (variant),
-- so the planner can keep variety week to week.
alter table video_scripts add column if not exists formula text;
alter table video_scripts add column if not exists variant text;
alter table archive_video_scripts add column if not exists formula text;
alter table archive_video_scripts add column if not exists variant text;
select jsonb_build_object('cols', (select jsonb_agg(column_name) from information_schema.columns where table_name = 'video_scripts' and column_name in ('formula', 'variant')),
  'refs_by_path', (select jsonb_object_agg(coalesce(path, 'none'), n) from (select path, count(*) as n from video_references where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and ugc_ok and status = 'candidate' group by 1) t)) as j;
