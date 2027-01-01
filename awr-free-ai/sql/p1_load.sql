-- P1: a report query on a column with NO index, run in a loop (same SQL text, so only the scan is wrong)
declare n number; t0 number := dbms_utility.get_time; s number := &1;
begin
  while dbms_utility.get_time - t0 < s*100 loop
    select sum(amount) into n from orders where cust_id = trunc(dbms_random.value(0,50000));
  end loop;
end;
/
