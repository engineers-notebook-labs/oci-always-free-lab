-- awr_extract.sql <begin_snap> <end_snap> : a ~30-line AWR summary for the AI (run as SYSDBA inside FREEPDB1)
set lines 160 pages 200 feedback off verify off heading on
col metric for a28
col event for a40
col wait_class for a14
col sql_text for a54
define b=&1
define e=&2
prompt == LOAD PROFILE (per second) ==
with s as (select (cast(max(end_interval_time) as date)-cast(min(begin_interval_time) as date))*86400 secs
           from dba_hist_snapshot where snap_id in (&e) or snap_id = &b+1),
d as (select stat_name, max(case when snap_id=&e then value end)-nvl(max(case when snap_id=&b then value end),0) v
      from dba_hist_sysstat where snap_id in (&b,&e)
      and stat_name in ('session logical reads','physical reads','execute count','parse count (total)','parse count (hard)','user commits')
      group by stat_name)
select stat_name metric, round(v/(select secs from s),1) per_sec from d order by stat_name;
prompt == TIME MODEL (seconds in the interval) ==
select stat_name metric, round((max(case when snap_id=&e then value end)-nvl(max(case when snap_id=&b then value end),0))/1e6,1) seconds
from dba_hist_sys_time_model where snap_id in (&b,&e)
and stat_name in ('DB time','DB CPU','sql execute elapsed time','parse time elapsed','hard parse elapsed time')
group by stat_name order by 2 desc;
prompt == TOP 5 WAIT EVENTS (foreground, not idle) ==
select * from (
 select event_name event, wait_class,
        max(case when snap_id=&e then total_waits_fg end)-nvl(max(case when snap_id=&b then total_waits_fg end),0) waits,
        round((max(case when snap_id=&e then time_waited_micro_fg end)-nvl(max(case when snap_id=&b then time_waited_micro_fg end),0))/1e6,1) seconds
 from dba_hist_system_event where snap_id in (&b,&e) and wait_class <> 'Idle'
 group by event_name, wait_class order by 4 desc nulls last) where seconds > 0 and rownum <= 5;   -- skip zero-second lines (the AI misread one)
prompt == TOP 5 SQL BY ELAPSED TIME ==
select * from (
 select q.sql_id, sum(q.executions_delta) execs, round(sum(q.elapsed_time_delta)/1e6,1) elapsed_s,
        round(sum(q.buffer_gets_delta)/greatest(sum(q.executions_delta),1)) gets_per_exec,
        substr(replace(dbms_lob.substr(t.sql_text,200,1),chr(10),' '),1,54) sql_text
 from dba_hist_sqlstat q left join dba_hist_sqltext t on t.sql_id=q.sql_id and t.dbid=q.dbid
 where q.snap_id > &b and q.snap_id <= &e
 group by q.sql_id, dbms_lob.substr(t.sql_text,200,1) order by 3 desc) where rownum <= 5;
