-- Version 1: only the 3 closest chunks go to the model
set long 20000 longchunksize 20000 pages 0 lines 110 feedback off
select ask_chunks('What is the default value of the Oracle Clusterware parameter misscount on Linux, and what is disktimeout?') from dual;
