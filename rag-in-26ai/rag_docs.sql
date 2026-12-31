-- RAG over ordinary documents: a PDF and a story book. The DATABASE reads the files, cuts them and stores vectors.
begin execute immediate 'drop table doc_chunks purge'; exception when others then null; end;
/
begin execute immediate 'drop table docs purge'; exception when others then null; end;
/
create table docs (name varchar2(60) primary key, body clob);
create table doc_chunks (name varchar2(60), chunk_id number, chunk_text varchar2(4000), emb vector(384));

-- 1. read each file: utl_to_text turns a PDF (or plain text) into text, inside the database
insert into docs
select f, dbms_vector_chain.utl_to_text(to_blob(bfilename('DOCS_DIR', f)))
from (select 'travel-leave-policy.pdf' f from dual union all select 'aesop.txt' from dual);
select name, dbms_lob.getlength(body) characters from docs;

-- 2. cut into chunks (the fables are cut at each "##" title), 3. a vector for every chunk
insert into doc_chunks (name, chunk_id, chunk_text)
select d.name, jt.chunk_id, jt.chunk_data
from docs d, dbms_vector_chain.utl_to_chunks(d.body,
       json(case when d.name like '%.txt' then '{"by":"words","max":"120","overlap":"0","split":"custom","custom_list":["##"],"normalize":"all"}'
                 else '{"by":"words","max":"120","overlap":"15","split":"recursively","normalize":"all"}' end)) c,
     json_table(c.column_value, '$' columns (chunk_id number path '$.chunk_id', chunk_data varchar2(4000) path '$.chunk_data')) jt;
update doc_chunks set emb = vector_embedding(minilm using chunk_text as data);
commit;
select name, count(*) chunks from doc_chunks group by name order by name;

-- ask_doc: the closest chunks of ONE document go to the model; nothing close enough = no guess
create or replace function ask_doc(doc varchar2, q varchar2, model varchar2 default 'phi4-mini') return clob is
  ctx clob; src varchar2(400); best number;
begin
  for r in (select chunk_id, chunk_text, vector_distance(emb, vector_embedding(minilm using q as data), cosine) d
            from doc_chunks where name = doc order by d fetch first 3 rows only) loop
    if best is null then best := r.d; end if;
    if r.d < 0.6 and r.d <= best + 0.1 then
      ctx := ctx || '[part ' || r.chunk_id || '] ' || r.chunk_text || chr(10);
      src := src || case when src is not null then ', ' end || 'part ' || r.chunk_id || ' (' || to_char(round(r.d,2),'0.99') || ')';
    end if;
  end loop;
  if ctx is null then
    return 'Not in ' || doc || ' (closest match distance ' || to_char(round(best,2),'0.99') || '). I will not guess.';
  end if;
  return dbms_vector_chain.utl_to_generate_text(
           'Answer the question using ONLY this text from ' || doc || '. Quote numbers and names exactly as written. ' ||
           'If the text does not contain the answer, say "Not in the document".' || chr(10) ||
           ctx || 'Question: ' || q || chr(10) || 'Answer in at most 3 sentences.',
           json('{"provider":"ollama","host":"local","url":"http://localhost:11434/api/generate","model":"' || model || '","options":{"temperature":0}}'))
         || chr(10) || '-- source: ' || doc || ', ' || src;
end;
/
