set long 20000 longchunksize 20000 pages 0 lines 110 feedback off
prompt === why did the inserts fail?
select ask_log('Why did the inserts into ORDER_LINES fail, and when?') from dual;
prompt === an error that never happened
select ask_log('Was there any ORA-00600 internal error?') from dual;
