-- DB-health robot user (run as SYSDBA). Only what the robot needs: take a snapshot, run ADDM, read its findings.
-- The password is asked for and never shown.
alter session set container = FREEPDB1;
accept pw char prompt 'Password for AWRBOT: ' hide
create user awrbot identified by "&pw" default tablespace users quota 50m on users;
grant create session, create procedure, advisor to awrbot;
grant execute on sys.dbms_workload_repository to awrbot;
grant execute on sys.dbms_addm to awrbot;
grant select on sys.awr_pdb_snapshot to awrbot;
grant select on sys.dba_addm_tasks to awrbot;
grant select on sys.dba_addm_findings to awrbot;
grant select on sys.dba_advisor_recommendations to awrbot;
grant select on sys.dba_advisor_actions to awrbot;
