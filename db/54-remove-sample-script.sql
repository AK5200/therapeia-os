-- remove the first sample script card (its reference was a quote video, not UGC)
delete from public.video_scripts where id = '5fce9d1f-27e9-4c61-9bc3-f9ab384e0520';
select 'removed' as ok, (select count(*) from public.video_scripts) as scripts_left;
