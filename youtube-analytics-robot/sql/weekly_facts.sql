-- run as YTSTATS: the checked numbers for the weekly report, as one JSON value (no AI involved here)
create or replace function weekly_facts return json as
  l date; b date; r json;
begin
  select max(snap_date) into l from channel_daily;
  select nvl(max(snap_date), min(snap_date)) into b from channel_daily where snap_date <= l - 7;
  if b is null then select min(snap_date) into b from channel_daily; end if;
  with now_v as (select * from video_daily where snap_date = l),
       base_v as (select * from video_daily where snap_date = b),
       v as (select n.video_id, n.title, n.views, n.likes, n.comments, n.duration_s,
                    case when n.duration_s <= 180 then 'short' else 'long' end kind,
                    n.views - nvl(o.views, 0) gained, n.published_at
             from now_v n left join base_v o on o.video_id = n.video_id)
  select json_object(
           'today' value to_char(l, 'YYYY-MM-DD'), 'since' value to_char(b, 'YYYY-MM-DD'),
           'days' value round(l - b),
           'subs_now' value (select subscribers from channel_daily where snap_date = l),
           'subs_then' value (select subscribers from channel_daily where snap_date = b),
           'views_now' value (select views from channel_daily where snap_date = l),
           'views_then' value (select views from channel_daily where snap_date = b),
           'videos' value (select count(*) from v),
           'shorts' value (select json_object('count' value count(*), 'views' value sum(views)) from v where kind = 'short'),
           'longs'  value (select json_object('count' value count(*), 'views' value sum(views),
                                              'median_views' value median(views)) from v where kind = 'long'),
           'top' value (select json_arrayagg(json_object('title' value title, 'views' value views, 'gained' value gained,
                                                         'kind' value kind, 'likes' value likes, 'comments' value comments)
                                             order by case when l = b then views else gained end desc returning json)
                        from (select * from v order by case when l = b then views else gained end desc fetch first 5 rows only))
           returning json)
  into r from dual;
  return r;
end;
/
show errors
select json_serialize(weekly_facts() pretty) from dual;
