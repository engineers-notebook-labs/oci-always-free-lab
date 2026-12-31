-- A tiny shop table for the demo (run as RAGLAB)
begin execute immediate 'drop table orders purge'; exception when others then null; end;
/
create table orders (id number primary key, status varchar2(20));
insert into orders values (1, 'NEW');
commit;
