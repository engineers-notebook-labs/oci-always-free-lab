-- health_facts(hours): take a snapshot now, run ADDM over the last <hours>, return the top 3 problems as JSON.
-- Numbers and findings come from Oracle. The AI later only explains them.
create or replace function health_facts(p_hours number default 24) return clob as
  pragma autonomous_transaction;            -- snapshot + ADDM commit; this lets us call it from a SELECT
  t  varchar2(60) := 'HEALTH_' || to_char(sysdate, 'YYYYMMDD_HH24MISS');
  b  number; e number; d number; j clob;
begin
  e := dbms_workload_repository.create_snapshot();
  select max(dbid) into d from awr_pdb_snapshot where snap_id = e;
  select min(snap_id) into b from awr_pdb_snapshot
   where dbid = d and snap_id < e and end_interval_time >= (select end_interval_time from awr_pdb_snapshot where dbid = d and snap_id = e)
                             - numtodsinterval(p_hours, 'HOUR')   -- same clock as the snapshots (not the session's time zone)
     and startup_time = (select startup_time from awr_pdb_snapshot where dbid = d and snap_id = e); -- ADDM cannot span a restart
  if b is null then commit; return '{"error":"not enough snapshots in the window"}'; end if;
  dbms_addm.analyze_db(t, b, e, d);
  for r in (select task_name from dba_addm_tasks
             where owner = user and task_name like 'HEALTH\_%' escape '\' and created < sysdate - 7) loop
    dbms_addm.delete(r.task_name);          -- keep one week of robot ADDM tasks
  end loop;
  select json_object(
           'db' value 'FREEPDB1', 'task' value t, 'begin_snap' value b, 'end_snap' value e,
           'from' value to_char(from_tz(cast(k.begin_time as timestamp), to_char(systimestamp, 'TZR')) at time zone 'Asia/Kolkata', 'DD Mon HH24:MI'),
           'to'   value to_char(from_tz(cast(k.end_time   as timestamp), to_char(systimestamp, 'TZR')) at time zone 'Asia/Kolkata', 'DD Mon HH24:MI'),
           'db_time_s' value round(k.database_time / 1e6), 'active_sessions' value k.active_sessions,
           'findings' value (
             select json_arrayagg(json_object(
                      'name' value f.finding_name, 'pct' value round(f.perc_active_sess, 1), 'message' value f.message,
                      'actions' value (select json_arrayagg(a.message)
                                         from dba_advisor_recommendations r join dba_advisor_actions a
                                           on a.task_id = r.task_id and a.rec_id = r.rec_id
                                        where r.task_id = f.task_id and r.finding_id = f.finding_id)
                    ) order by f.impact desc returning clob)
               from (select * from dba_addm_findings
                      where task_id = k.task_id and type = 'PROBLEM' order by impact desc fetch first 3 rows only) f)
           returning clob)
    into j from dba_addm_tasks k where k.owner = user and k.task_name = t;
  commit;
  return j;
end;
/
show errors
