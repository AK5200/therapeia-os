-- Makeover 2026-12-29 (Deep): fresh board, three products (no capsules), reference paths for the three formulas.
-- Nothing is lost: every removed row is copied into a locked archive_* table first.
create table if not exists public.archive_video_scripts as select now() as archived_at, s.* from public.video_scripts s where false;
create table if not exists public.archive_script_weeks as select now() as archived_at, w.* from public.script_weeks w where false;
create table if not exists public.archive_content_ledger as select now() as archived_at, c.* from public.content_ledger c where false;
create table if not exists public.archive_approvals as select now() as archived_at, a.* from public.approvals a where false;
create table if not exists public.archive_post_revisions as select now() as archived_at, r.* from public.post_revisions r where false;
alter table public.archive_video_scripts enable row level security;
alter table public.archive_script_weeks enable row level security;
alter table public.archive_content_ledger enable row level security;
alter table public.archive_approvals enable row level security;
alter table public.archive_post_revisions enable row level security;
revoke all on public.archive_video_scripts, public.archive_script_weeks, public.archive_content_ledger, public.archive_approvals, public.archive_post_revisions from anon, authenticated;

insert into public.archive_video_scripts select now(), s.* from public.video_scripts s where s.client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';
insert into public.archive_script_weeks select now(), w.* from public.script_weeks w where w.client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';
insert into public.archive_content_ledger select now(), c.* from public.content_ledger c where c.client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';
insert into public.archive_approvals select now(), a.* from public.approvals a where a.client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and a.kind = 'post_publish';
insert into public.archive_post_revisions select now(), r.* from public.post_revisions r where r.post_id in (select id from public.content_ledger where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208');

delete from public.approvals where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and kind = 'post_publish';
delete from public.content_ledger where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';
delete from public.video_scripts where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';
delete from public.script_weeks where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208';

-- references: back in the pool, and each one can carry the formula path it fits
alter table public.video_references add column if not exists path text;
update public.video_references set status = 'candidate' where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and status in ('approved', 'used') and ugc_ok;

-- three products only: capsules are paused (products and their facts), not deleted
update public.products set active = false where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and slug in ('ksm66-ashwagandha-capsules', 'trublk-shilajit-capsules');
alter table public.approved_facts add column if not exists status_before text;
alter table public.approved_facts drop constraint if exists approved_facts_status_check;
alter table public.approved_facts add constraint approved_facts_status_check check (status = any (array['approved', 'reword', 'blocked', 'paused']));
update public.approved_facts set status_before = status, status = 'paused'
where client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208' and product_slug in ('ksm66-ashwagandha-capsules', 'trublk-shilajit-capsules') and status <> 'paused';

insert into public.events (client_id, actor, type, ref_table, data) values ('3034c840-dfc2-4c85-b949-bc8d4fd69208', 'claude', 'board_reset', 'content_ledger', '{"reason": "Deep makeover 2026-12-29: three products, three formulas", "archived_to": "archive_* tables"}'::jsonb);

select jsonb_build_object(
  'left', jsonb_build_object('scripts', (select count(*) from public.video_scripts), 'posts', (select count(*) from public.content_ledger), 'post_approvals', (select count(*) from public.approvals where kind = 'post_publish'), 'pack_links', (select count(*) from public.script_weeks)),
  'archived', jsonb_build_object('scripts', (select count(*) from public.archive_video_scripts), 'posts', (select count(*) from public.archive_content_ledger), 'approvals', (select count(*) from public.archive_approvals), 'revisions', (select count(*) from public.archive_post_revisions)),
  'products_active', (select jsonb_agg(slug) from public.products where active),
  'facts', (select jsonb_agg(x) from (select status, count(*) n from public.approved_facts group by 1) x),
  'refs_in_pool', (select count(*) from public.video_references where status = 'candidate' and ugc_ok),
  'kb_md5', (select jsonb_object_agg(id, md5(body)) from public.kb_sections where id in ('arch.comparison', 'arch.faq', 'hook.question', 'voice.who', 'funnel.conversion', 'funnel.trust'))
) as j;
