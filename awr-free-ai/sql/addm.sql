-- addm.sql <begin> <end> : ADDM for one snapshot pair, full text report (run with sys.sh)
set long 1000000 longchunksize 1000000 lines 200 pages 0 trimspool on
var t varchar2(60)
begin :t := 'ADDM_&1._&2._' || to_char(sysdate, 'HH24MISS'); dbms_addm.analyze_db(:t, &1, &2); end;
/
select dbms_addm.get_report(:t) from dual;
