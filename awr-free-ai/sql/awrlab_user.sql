-- run as SYSDBA:  sysdba  then  @awrlab_user.sql   (asks for a new password, hidden)
alter session set container = FREEPDB1;
set verify off
accept pw char prompt 'New password for AWRLAB: ' hide
create user awrlab identified by "&pw" default tablespace users quota 1g on users;
grant create session, create table, create procedure to awrlab;
grant execute on dbms_session to awrlab;
undefine pw
