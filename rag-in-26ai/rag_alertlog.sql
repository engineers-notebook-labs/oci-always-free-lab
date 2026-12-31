-- The database reads its own alert log: load it as a CLOB, cut it into chunks, embed, ask.
-- (run as RAGLAB; SYS created directory DIAG_TRACE on the trace folder and granted READ)
begin execute immediate 'drop table log_chunks purge'; exception when others then null; end;
/
create table log_chunks (chunk_id number, chunk_text varchar2(4000), emb vector(384));
declare
  f bfile := bfilename('DIAG_TRACE', 'alert_FREE.log'); c clob; c2 clob; d integer := 1; s integer := 1; l integer := 0; w integer;
begin
  dbms_lob.createtemporary(c, true); dbms_lob.createtemporary(c2, true);
  dbms_lob.fileopen(f);
  dbms_lob.loadclobfromfile(c, f, dbms_lob.getlength(f), d, s, 0, l, w);
  dbms_lob.fileclose(f);
  -- only the last ~60 KB (the recent part of the log)
  dbms_lob.copy(c2, c, 60000, 1, greatest(1, dbms_lob.getlength(c) - 60000));
  insert into log_chunks (chunk_id, chunk_text)
  select jt.chunk_id, jt.chunk_data
  from dbms_vector_chain.utl_to_chunks(c2, json('{"by":"words","max":"80","overlap":"10","split":"newline","normalize":"none"}')) t,
       json_table(t.column_value, '$' columns (chunk_id number path '$.chunk_id', chunk_data varchar2(4000) path '$.chunk_data')) jt;
end;
/
update log_chunks set emb = vector_embedding(minilm using chunk_text as data);
commit;
select count(*) chunks from log_chunks;

create or replace function ask_log(q varchar2, model varchar2 default 'phi4-mini') return clob is
  ctx clob;
begin
  for r in (select chunk_id, chunk_text from log_chunks
            order by vector_distance(emb, vector_embedding(minilm using q as data), cosine) fetch first 4 rows only) loop
    ctx := ctx || '--- log part ' || r.chunk_id || chr(10) || r.chunk_text || chr(10);
  end loop;
  return dbms_vector_chain.utl_to_generate_text(
           'These are parts of an Oracle alert log. Answer using ONLY these lines, quote the timestamps and error codes exactly. ' ||
           'If the lines do not answer it, say "Not in this log".' || chr(10) || ctx || 'Question: ' || q || chr(10) || 'Answer in at most 4 sentences.',
           json('{"provider":"ollama","host":"local","url":"http://localhost:11434/api/generate","model":"' || model || '","options":{"temperature":0}}'));
end;
/
