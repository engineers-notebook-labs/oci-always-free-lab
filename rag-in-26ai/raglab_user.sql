-- The lab user that owns the notes, the vectors and the query library. Run as SYSDBA:  @raglab_user.sql
alter session set container=FREEPDB1;
set verify off
accept pw char prompt 'Password for RAGLAB: ' hide
create user raglab identified by "&pw" default tablespace users quota unlimited on users;
grant db_developer_role, create mining model to raglab;
create or replace directory model_dir as '/opt/oracle/models';
grant read on directory model_dir to raglab;
