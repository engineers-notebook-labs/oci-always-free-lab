-- Library of hand-checked DBA queries (Engineer's Notebook). The AI starts from these.
begin execute immediate 'drop table verified_sql purge'; exception when others then null; end;
/
create table verified_sql (id number primary key, question varchar2(200), sql_text clob, emb vector(384));
insert into verified_sql (id, question, sql_text) values (1, 'Which session is blocking which other session (row lock, enqueue wait)? Why are orders or the app stuck, frozen, hanging, waiting?',
q'[select w.sid waiting_sid, w.seconds_in_wait secs, w.event, b.sid blocking_sid, b.username blocking_user, b.status blocking_status,
       (select max(sql_text) from v$sql q where q.sql_id = w.sql_id) waiting_sql
from v$session w join v$session b on b.sid = w.blocking_session
where w.blocking_session is not null order by w.seconds_in_wait desc]');
insert into verified_sql (id, question, sql_text) values (2, 'How full is each tablespace, free space percent, which tablespace is running out of space?',
q'[select d.tablespace_name, round(d.mb) size_mb, round(nvl(f.mb,0)) free_mb, round(100*nvl(f.mb,0)/d.mb,1) pct_free_now,
       d.autoext, round(d.max_mb) can_grow_to_mb, round(100*(d.max_mb - d.mb + nvl(f.mb,0))/d.max_mb,1) pct_free_of_max
from (select tablespace_name, sum(bytes)/1048576 mb, max(autoextensible) autoext,
             sum(decode(autoextensible,'YES',greatest(maxbytes,bytes),bytes))/1048576 max_mb
      from dba_data_files group by tablespace_name) d
left join (select tablespace_name, sum(bytes)/1048576 mb from dba_free_space group by tablespace_name) f on f.tablespace_name = d.tablespace_name
order by pct_free_of_max]');
insert into verified_sql (id, question, sql_text) values (3, 'Slowest SQL statements by average elapsed time per execution',
q'[select sql_id, round(elapsed_time/nullif(executions,0)/1e6,2) avg_secs, executions, substr(sql_text,1,60) sql_text
from v$sql where executions > 0 order by elapsed_time/nullif(executions,0) desc fetch first 5 rows only]');
insert into verified_sql (id, question, sql_text) values (4, 'What are active sessions waiting on right now, top wait events',
q'[select event, count(*) sessions, max(seconds_in_wait) max_secs from v$session
where status = 'ACTIVE' and username is not null group by event order by sessions desc]');
insert into verified_sql (id, question, sql_text) values (5, 'Long running active user sessions, who has been running the longest',
q'[select sid, serial#, username, program, event, seconds_in_wait secs from v$session
where status = 'ACTIVE' and username is not null order by seconds_in_wait desc fetch first 10 rows only]');
update verified_sql set emb = vector_embedding(minilm using question as data);
commit;
-- give the read-only user access (skipped if RAGREAD does not exist yet; ragread_user.sql grants it too)
begin execute immediate 'grant select on verified_sql to ragread'; exception when others then null; end;
/
select id, round(vector_distance(emb, vector_embedding(minilm using 'is any tablespace almost full?' as data), cosine),3) dist
from verified_sql order by dist fetch first 2 rows only;
