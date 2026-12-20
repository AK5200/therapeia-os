-- Rule keeper (Dec 2026): every change note from the owner is judged once by the Revisions worker:
-- one-off fix / new standing rule / merge into an existing rule / replace one / blocked. Rules go live at once
-- (no 3-times counter, no approval step); every rule is visible in More → AI learning with an off switch.
alter table public.post_revisions add column if not exists rule_judged_at timestamptz;
alter table public.post_revisions add column if not exists rule_decision jsonb;
-- notes before today were handled by the old counter: do not re-judge them in the live branch
update public.post_revisions set rule_judged_at = now() where rule_judged_at is null;

-- the two proposals waiting since 18 Dec are replaced by three cleaned-up rules
update public.approvals set status = 'rejected', decided_by = 'rule keeper', decided_at = now(),
       note = 'Superseded: rewritten as clean rules by the rule keeper'
 where kind = 'prompt_update' and status = 'pending';

with c as (select id from public.clients where id = '3034c840-dfc2-4c85-b949-bc8d4fd69208'),
ret as (
  update public.learned_rules set status = 'retired', retired_at = now()
   where client_id = (select id from c) and status = 'active' and category in ('image_product', 'headline_copy', 'format_structure')
  returning id
)
insert into public.learned_rules (client_id, agent, category, rule_text, evidence, created_by)
select (select id from c), v.agent, v.category, v.rule_text,
       coalesce((select array_agg(r.id) from public.post_revisions r where r.note ilike any (v.pats)), '{}'), 'rule keeper (owner notes)'
from (values
  ('art_director', 'image_product',
   'When a shilajit post shows a product, show the pre-dosed TRUBLK resin sachet (the matte rust-red square snap sachet from the reference photos) as the main product: it is the brand''s point of difference. Never a jar, loose resin or a generic pack.',
   array['%sachet%', '%pre doze%', '%predose%']),
  ('copywriter', 'headline_copy',
   'On ashwagandha posts, the cover headline uses the word "Ashwagandha" as the hook, early in the line, and marks it as the accent word so it is styled differently.',
   array['%ashwgandha%hook%', '%ashwagandha%hook%']),
  ('copywriter', 'format_structure',
   'Education carousels may end with one product reveal slide (just before the CTA): name the product and what is in it, structure/function wording only, no claims beyond the approved facts.',
   array['%product reveal%'])
) as v(agent, category, rule_text, pats);

select (select count(*) from public.learned_rules where status = 'active' and client_id = '3034c840-dfc2-4c85-b949-bc8d4fd69208') as active_rules;
