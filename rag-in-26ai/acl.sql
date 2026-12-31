-- Allow the lab user to call the local model on localhost:11434 only. Run as SYSDBA:  @acl.sql
alter session set container=FREEPDB1;
begin
  dbms_network_acl_admin.append_host_ace(host => 'localhost', lower_port => 11434, upper_port => 11434,
    ace => xs$ace_type(privilege_list => xs$name_list('http'), principal_name => 'RAGLAB', principal_type => xs_acl.ptype_db));
end;
/
