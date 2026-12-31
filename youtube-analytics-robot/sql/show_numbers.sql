-- on-camera queries (run as YTSTATS). Engineer's Notebook channel only.
set lines 100 pages 50 feedback off verify off
col title format a52 trunc
col kind format a5
col of_all format a6
define CH = '<YOUR_CHANNEL_ID>'

prompt
prompt == 1. The channel today ==
select snap_date, subscribers, views, videos
from   channel_daily where channel_id = '&CH'
order  by snap_date desc fetch first 1 row only;

prompt
prompt == 2. Shorts vs long videos ==
select case when duration_s <= 180 then 'Short' else 'Long' end as kind,
       count(*) as videos, sum(views) as views,
       median(views) as typical_views
from   video_daily
where  channel_id = '&CH'
and    snap_date = (select max(snap_date) from video_daily where channel_id = '&CH')
group  by case when duration_s <= 180 then 'Short' else 'Long' end;

prompt
prompt == 3. Top 5 videos and their share of ALL views ==
select title, views,
       to_char(round(100 * ratio_to_report(views) over (), 0)) || '%' as of_all
from   video_daily
where  channel_id = '&CH'
and    snap_date = (select max(snap_date) from video_daily where channel_id = '&CH')
order  by views desc fetch first 5 rows only;
