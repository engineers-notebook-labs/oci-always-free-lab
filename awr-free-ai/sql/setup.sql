-- as AWRLAB: the tables for the three planted problems
drop table if exists orders purge;
drop table if exists hot purge;
create table orders (id number primary key, cust_id number, status varchar2(10), amount number(10,2), created date, pad varchar2(100));
insert /*+ append */ into orders
  select level, mod(level*7919, 50000), case mod(level,5) when 0 then 'OPEN' else 'DONE' end,
         round(dbms_random.value(1,500),2), sysdate - mod(level,365), rpad('x',100,'x')
  from dual connect by level <= 2000000;
commit;
create table hot (id number primary key, cnt number);
insert into hot select level, 0 from dual connect by level <= 50;
commit;
exec dbms_stats.gather_table_stats(user,'ORDERS')
exec dbms_stats.gather_table_stats(user,'HOT')
select count(*) orders_rows, round(sum(vsize(pad))/1048576) pad_mb from orders;
