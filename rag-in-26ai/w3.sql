-- Search by meaning: plain words in, the closest note out (no keywords shared)
set lines 120 pages 50 feedback off verify off
col note format a34
define q = "saving new orders gets slow only when both machines are busy at the same time"
prompt &q
select name note, round(min(vector_distance(emb, vector_embedding(minilm using '&q' as data), cosine)),3) distance
from note_chunks group by name order by distance fetch first 2 rows only;
define q = "big messages between the two servers vanish, small test messages arrive fine"
prompt &q
select name note, round(min(vector_distance(emb, vector_embedding(minilm using '&q' as data), cosine)),3) distance
from note_chunks group by name order by distance fetch first 2 rows only;
define q = "two servers lost contact and one of them restarted by itself"
prompt &q
select name note, round(min(vector_distance(emb, vector_embedding(minilm using '&q' as data), cosine)),3) distance
from note_chunks group by name order by distance fetch first 2 rows only;
define q = "the update said it was installed everywhere, but the bug is still there"
prompt &q
select name note, round(min(vector_distance(emb, vector_embedding(minilm using '&q' as data), cosine)),3) distance
from note_chunks group by name order by distance fetch first 2 rows only;
define q = "strange link-local addresses appeared on my cluster network card"
prompt &q
select name note, round(min(vector_distance(emb, vector_embedding(minilm using '&q' as data), cosine)),3) distance
from note_chunks group by name order by distance fetch first 2 rows only;
