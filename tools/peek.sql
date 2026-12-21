select 'insights' t, origin||'/'||coalesce(gate,'-')||'/'||coalesce(status,'-') k, count(*)::text n from insights group by 1,2
union all select 'signals', kind||'/'||coalesce(relevance::text,'-'), count(*)::text from signals where created_at > now()-interval '21 days' group by 1,2
union all select 'facts', status||'/'||coalesce(ingredient,'-')||'/'||coalesce(claim_type,'-'), count(*)::text from approved_facts group by 1,2
union all select 'product', slug, name||' | '||coalesce(ingredient,'')||' | '||left(coalesce(notes,''),200) from products where active
union all select 'kb', id, left(title,60) from kb_sections where id like 'vid.%'
union all select 'refs', week_start::text||'/'||status, count(*)::text from video_references group by 1,2
order by 1,2;
