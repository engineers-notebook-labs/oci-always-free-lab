-- as SYSDBA: take an AWR snapshot inside FREEPDB1 and print its id
alter session set container = FREEPDB1;
set serveroutput on feedback off
declare id number; begin id := dbms_workload_repository.create_snapshot; dbms_output.put_line('SNAP_ID='||id); end;
/
exit
