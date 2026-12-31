-- Let ONLY the lab user RAGLAB read the alert log folder (never the read-only RAGREAD). Run as SYSDBA:  @alert_dir.sql
alter session set container=FREEPDB1;
create or replace directory diag_trace as '/opt/oracle/diag/rdbms/free/FREE/trace';
grant read on directory diag_trace to raglab;
