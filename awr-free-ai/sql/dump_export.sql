-- dump_export.sql <begin> <end> : export one snapshot pair as an AWR dump file (run with sys.sh, inside FREEPDB1)
create or replace directory awr_dump as '/opt/oracle/awrdump';
col d new_value dbid noprint
select max(dbid) d from awr_pdb_snapshot where snap_id = &1;
define num_days=1
define begin_snap=&1
define end_snap=&2
define directory_name=AWR_DUMP
define file_name=awr_p3
define include_sqlmon=NO
@?/rdbms/admin/awrextr.sql
