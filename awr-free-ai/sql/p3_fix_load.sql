-- P3 fixed: same lookup with a bind variable -> parsed once, reused
declare n number; t0 number := dbms_utility.get_time; s number := &1;
begin
  while dbms_utility.get_time - t0 < s*100 loop
    execute immediate 'select amount from orders where id = :id' into n using trunc(dbms_random.value(1,2000000));
  end loop;
end;
/
