-- run as YTSTATS: one call saves the whole day. p_doc is a native JSON value sent by n8n.
alter table video_daily modify (title varchar2(400 char));
create or replace procedure save_snapshot(p_doc in json) as
  d date := to_date(json_value(p_doc, '$.snap_date'), 'YYYY-MM-DD');
begin
  merge into channel_daily c
  using (select d snap_date,
                json_value(p_doc, '$.channel.subscribers' returning number) subs,
                json_value(p_doc, '$.channel.views'       returning number) vws,
                json_value(p_doc, '$.channel.videos'      returning number) vids
         from dual) x
  on (c.snap_date = x.snap_date)
  when matched then update set c.subscribers = x.subs, c.views = x.vws, c.videos = x.vids, c.taken_at = systimestamp
  when not matched then insert (snap_date, subscribers, views, videos) values (x.snap_date, x.subs, x.vws, x.vids);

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
  when not matched then insert (snap_date, video_id, title, published_at, duration_s, views, likes, comments)
                        values (x.snap_date, x.video_id, x.title, x.published, x.duration_s, x.views, x.likes, x.comments);
  commit;
end;
/
show errors
