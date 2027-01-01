-- dump_load.sql : load the dump into ANOTHER container (here: the CDB root), as if it were another database
alter session set container = CDB$ROOT;
create or replace directory awr_dump as '/opt/oracle/awrdump';
define directory_name=AWR_DUMP
define file_name=awr_p3
define schema_name=AWR_STAGE
define default_tablespace=SYSAUX
define temporary_tablespace=TEMP
@?/rdbms/admin/awrload.sql
set heading on lines 100 pages 50
select dbid, min(snap_id) first_snap, max(snap_id) last_snap, count(*) snaps from dba_hist_snapshot group by dbid order by 1;
