-- P2: every session updates the SAME row and holds the lock a little (a hot row)
declare t0 number := dbms_utility.get_time; s number := &1; k number := &2;
begin
  while dbms_utility.get_time - t0 < s*100 loop
    update hot set cnt = cnt + 1 where id = k;
    dbms_session.sleep(0.05);
    commit;
  end loop;
end;
/
