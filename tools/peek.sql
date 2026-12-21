select table_name, string_agg(column_name||':'||udt_name, ', ' order by ordinal_position) as cols
from information_schema.columns where table_schema='public'
  and table_name in (select table_name from information_schema.tables where table_schema='public' and table_type='BASE TABLE')
group by table_name order by table_name;
