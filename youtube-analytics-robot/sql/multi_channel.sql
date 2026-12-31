-- run as YTSTATS: from one channel to many. The channel list lives in a table; n8n reads it.
create table channels (
  channel_id varchar2(30) primary key,
  name       varchar2(100 char),
  about      varchar2(300 char),
  active     varchar2(1) default 'Y'
);
insert into channels values ('<YOUR_CHANNEL_ID>', '<your channel name>',
  '<one line about your channel: topics, long videos and Shorts>', 'Y');
commit;

alter table channel_daily add (channel_id varchar2(30) default '<YOUR_CHANNEL_ID>' not null);
alter table channel_daily drop primary key;
alter table channel_daily add constraint channel_daily_pk primary key (channel_id, snap_date);
alter table video_daily add (channel_id varchar2(30) default '<YOUR_CHANNEL_ID>' not null);

create or replace procedure save_snapshot(p_doc in json) as
  d  date := to_date(json_value(p_doc, '$.snap_date'), 'YYYY-MM-DD');
  ch varchar2(30) := json_value(p_doc, '$.channel_id');
begin
  merge into channel_daily c
  using (select ch channel_id, d snap_date,
                json_value(p_doc, '$.channel.subscribers' returning number) subs,
                json_value(p_doc, '$.channel.views'       returning number) vws,
                json_value(p_doc, '$.channel.videos'      returning number) vids
         from dual) x
  on (c.channel_id = x.channel_id and c.snap_date = x.snap_date)
  when matched then update set c.subscribers = x.subs, c.views = x.vws, c.videos = x.vids, c.taken_at = systimestamp
  when not matched then insert (channel_id, snap_date, subscribers, views, videos) values (x.channel_id, x.snap_date, x.subs, x.vws, x.vids);

  merge into video_daily v
  using (select d snap_date, j.*
         from json_table(p_doc, '$.videos[*]' columns (
                video_id   varchar2(20)       path '$.id',
                title      varchar2(400 char) path '$.title',
                published  timestamp          path '$.published',
                duration_s number             path '$.duration_s',
                views      number             path '$.views',
                likes      number             path '$.likes',
                comments   number             path '$.comments')) j) x
  on (v.snap_date = x.snap_date and v.video_id = x.video_id)
  when matched then update set v.title = x.title, v.published_at = x.published, v.duration_s = x.duration_s,
                               v.views = x.views, v.likes = x.likes, v.comments = x.comments
  when not matched then insert (channel_id, snap_date, video_id, title, published_at, duration_s, views, likes, comments)
                        values (ch, x.snap_date, x.video_id, x.title, x.published, x.duration_s, x.views, x.likes, x.comments);
  commit;
end;
/
show errors
