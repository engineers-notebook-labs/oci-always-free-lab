-- addm_findings.sql : the problems ADDM found in its latest run, biggest first, with its first advice
set lines 104 pages 100 heading on
col finding for a32
col pct for 990.9
col advice for a62 word_wrapped
with t as (select max(task_id) keep (dense_rank last order by created) id from dba_addm_tasks where task_name like 'ADDM\_%' escape '\')
select f.finding_name finding, round(f.perc_active_sess, 1) pct,
       (select min(a.message) keep (dense_rank first order by a.rec_id, a.action_id)
          from dba_advisor_recommendations r join dba_advisor_actions a on a.task_id = r.task_id and a.rec_id = r.rec_id
         where r.task_id = f.task_id and r.finding_id = f.finding_id) advice
  from dba_addm_findings f, t
 where f.task_id = t.id and f.type = 'PROBLEM'
 order by f.impact desc fetch first 3 rows only;
