-- Fill the small tablespace until Oracle says no (run as RAGLAB)
begin execute immediate 'drop table order_lines purge'; exception when others then null; end;
/
create table order_lines (id number, note varchar2(1000)) tablespace orders_ts;
begin
  for i in 1 .. 100000 loop
    insert into order_lines values (i, rpad('order line', 1000, 'x'));
    if mod(i, 500) = 0 then commit; end if;
  end loop;
end;
/
commit;
select count(*) order_lines_saved from order_lines;
