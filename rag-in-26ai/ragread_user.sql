-- Read-only user for the "ask the database" assistant. Run as SYSDBA in the PDB:
--   alter session set container=FREEPDB1;   then   @ragread_user.sql   (asks for the password, hidden)
-- It can only SELECT these objects. Nothing else: no tables of its own, no DML.
set verify off
accept pw char prompt 'Password for RAGREAD: ' hide
create user ragread identified by "&pw";
grant create session to ragread;
-- grant on the V_$ views: a grant on "v$session" itself gives ORA-02030
grant select on sys.v_$session to ragread;
grant select on sys.v_$sql to ragread;
grant select on sys.dba_data_files to ragread;
grant select on sys.dba_free_space to ragread;
grant select on raglab.orders to ragread;
grant select on raglab.verified_sql to ragread;
-- so it can turn a question into a vector
grant select on mining model raglab.minilm to ragread;
