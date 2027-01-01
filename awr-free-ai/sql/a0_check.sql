-- a0_check.sql : is AWR allowed and running here? (26ai Free includes Diagnostics + Tuning Pack)
set lines 120 pages 50 heading on
col name for a34
col value for a22
select name, value from v$parameter
 where name in ('control_management_pack_access', 'awr_pdb_autoflush_enabled', 'cpu_count');
col snap_interval for a20
col retention for a20
select snap_interval, retention from awr_pdb_wr_control;
select count(*) snapshots_kept from awr_pdb_snapshot;
