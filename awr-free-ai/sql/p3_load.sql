-- P3: the same lookup sent with the number glued into the text (no bind variable) -> a hard parse every time
declare n number; t0 number := dbms_utility.get_time; s number := &1;
begin
  while dbms_utility.get_time - t0 < s*100 loop
    execute immediate 'select amount from orders where id = ' || trunc(dbms_random.value(1,2000000)) into n;
  end loop;
end;
/
