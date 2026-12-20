-- Rule keeper (Dec 2026): every change note from the owner is judged once by the Revisions worker:
-- one-off fix / new standing rule / merge into an existing rule / replace one / blocked.
-- Rules go live at once (no 3-times counter, no approval step), max 12 per step (words / images),
-- and every rule is visible in More -> AI learning with an on/off switch.
-- 'draft' = made by the replay of old notes; the pipeline only reads 'active', so drafts change nothing until switched on.

alter table public.learned_rules drop constraint if exists learned_rules_status_check;
alter table public.learned_rules add constraint learned_rules_status_check check (status in ('active','retired','draft'));
drop index if exists public.learned_rules_one_active;          -- several rules per category are allowed now
alter table public.learned_rules add column if not exists source_note text;   -- the owner's words that led to the rule
alter table public.learned_rules add column if not exists why text;           -- the rule keeper's one-line reason
alter table public.learned_rules add column if not exists replaced_by uuid;   -- set when merged into / replaced by a newer rule

alter table public.post_revisions add column if not exists rule_judged_at timestamptz;
alter table public.post_revisions add column if not exists rule_decision jsonb;
-- old notes are judged by the replay (draft rules), never by the live branch
update public.post_revisions set rule_judged_at = now() where rule_judged_at is null;

-- the two proposals from the old 3-times counter are superseded by the rule keeper
update public.approvals set status = 'rejected', decided_by = 'rule keeper', decided_at = now(),
       note = 'Superseded: the rule keeper now turns notes into rules directly'
 where kind = 'prompt_update' and status = 'pending';

-- on/off switch for the OS (owners and admins). Turning on respects the 12-per-step limit.
create or replace function public.os_set_rule(p_rule uuid, p_on boolean)
returns public.learned_rules language plpgsql security definer set search_path = public as $$
declare r public.learned_rules; who text := auth.email(); n int;
begin
  select * into r from public.learned_rules where id = p_rule for update;
  if r.id is null then raise exception 'Not found'; end if;
  if coalesce(public.os_role(r.client_id) in ('owner','admin'), false) is false then raise exception 'Only owners and admins can change rules'; end if;
  if p_on then
    select count(*) into n from public.learned_rules where client_id = r.client_id and agent = r.agent and status = 'active' and id <> r.id;
    if n >= 12 then raise exception 'This step already has 12 rules. Turn one off first.'; end if;
    update public.learned_rules set status = 'active', retired_at = null where id = p_rule returning * into r;
  else
    update public.learned_rules set status = 'retired', retired_at = now() where id = p_rule returning * into r;
  end if;
  insert into public.events (client_id, actor, type, ref_table, ref_id) values (r.client_id, who, case when p_on then 'rule.on' else 'rule.off' end, 'learned_rules', p_rule);
  return r;
end $$;
revoke all on function public.os_set_rule(uuid, boolean) from public, anon;
grant execute on function public.os_set_rule(uuid, boolean) to authenticated;

select 'rule keeper ready' as ok,
       (select count(*) from public.post_revisions where rule_judged_at is not null) as notes_marked,
       (select count(*) from public.approvals where kind = 'prompt_update' and status = 'pending') as pending_left;
