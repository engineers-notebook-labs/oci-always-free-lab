-- run as YTSTATS in FREEPDB1: the robot's two tables + a "what changed" view
create table channel_daily (
  snap_date    date primary key,
  subscribers  number,
  views        number,
  videos       number,
  taken_at     timestamp default systimestamp
);
create table video_daily (
  snap_date    date,
  video_id     varchar2(20),
  title        varchar2(200),
  published_at timestamp,
  duration_s   number,
  views        number,
  likes        number,
  comments     number,
  constraint video_daily_pk primary key (snap_date, video_id)
);
-- views gained since the day before, per video
create or replace view video_gain as
select d.snap_date, d.video_id, d.title, d.views,
       d.views - lag(d.views) over (partition by d.video_id order by d.snap_date) as views_gained
from video_daily d;
