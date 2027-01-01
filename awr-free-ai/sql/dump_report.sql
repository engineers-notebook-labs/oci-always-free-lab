-- dump_report.sql <begin> <end> : the AWR report, read from the LOADED copy in the CDB root
alter session set container = CDB$ROOT;
set lines 104 pages 0 heading off
col d new_value d noprint
select max(dbid) d from dba_hist_snapshot where snap_id = &1 and dbid <> (select dbid from v$database);
select output from table(dbms_workload_repository.awr_report_text(&d, 1, &1, &2));
