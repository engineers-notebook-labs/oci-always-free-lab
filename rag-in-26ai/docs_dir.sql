-- A folder the database can read documents from. Run as SYSDBA:  @docs_dir.sql
alter session set container=FREEPDB1;
create or replace directory docs_dir as '/opt/oracle/docs';
grant read on directory docs_dir to raglab;
