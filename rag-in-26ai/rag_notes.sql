-- RAG over our own RAC notes, all in SQL (Oracle AI Database 26ai Free + Ollama on localhost)
begin execute immediate 'drop table note_chunks purge'; exception when others then null; end;
/
begin execute immediate 'drop table notes purge'; exception when others then null; end;
/
create table notes (name varchar2(60) primary key, body clob);
create table note_chunks (name varchar2(60), chunk_id number, chunk_text varchar2(4000), emb vector(384));
declare b clob := q'~# gc buffer busy: two nodes fighting over the same block (lab notes)

Symptom: inserts get slow only when the application runs on BOTH nodes. Top waits are
"gc buffer busy acquire" and "gc buffer busy release". On one node alone it is fast.

Why: in RAC each block has one current version, and it travels between instances over the interconnect.
When many sessions on two nodes change the same block at the same moment, they queue for it.
The classic case is a "right-hand" index: the key comes from a sequence or a timestamp, so every new row
goes into the same last leaf block of the index. Both nodes want that one block all the time.

Things that help (pick after you measure, not all at once):
- A scalable sequence (18c and later, SCALE), or a sequence with a large CACHE and NOORDER, so each instance takes numbers from its own range and new
  keys land in different blocks. (ORDER forces the instances to agree on every number.)
- A hash-partitioned index, which spreads the "last block" over many partitions.
- A reverse key index (good for inserts, but range scans on that index stop working well).
- Application affinity: send the work for one table, or one customer group, to one node.

Where to look: AWR or ASH for the top segments by gc buffer busy, and v$active_session_history
with current_obj# to find the hot object (AWR and ASH need the Diagnostics Pack licence).
Note: "gc" here means global cache, not garbage collection.
~'; begin insert into notes values ('rac-gc-buffer-busy.md', b); end;
/
declare b clob := q'~# HAIP: the 169.254 addresses on the private network (lab notes)

Symptom: after an OS change, a firewall rule or a network script change, the ASM or database instance
will not start on one node, or the cluster logs show trouble on the private network, although the
private IPs you configured still ping.

Why: since 11.2.0.2, Grid Infrastructure adds Highly Available IP addresses (HAIP) on the private
interfaces. They come from the link-local range 169.254.0.0/16 and you do not configure them yourself.
ASM and the database instances talk over these HAIP addresses, not over the IP you typed during install.
With up to four private interfaces, the traffic is spread across them, and if one interface fails its
HAIP moves to a surviving interface.

Typical causes when HAIP breaks:
- A firewall that blocks 169.254.0.0/16 on the private interfaces.
- The OS adds its own 169.254.0.0/16 (zeroconf) route on another NIC, so HAIP traffic goes the wrong way.
  On Linux, NOZEROCONF=yes in /etc/sysconfig/network stops that.
- Several private NICs in the SAME subnet with strict reverse path filtering (rp_filter=1): set
  rp_filter to 0 or 2 for those NICs. Oracle recommends a separate subnet for each private NIC.
- A subnet, netmask or MTU mismatch between the nodes on the same private interface.
Note: if the database parameter cluster_interconnects is set, the database does not use HAIP.

Where to look: `ip addr` on the private NIC (you should see a 169.254.x.x address next to your own),
`crsctl stat res ora.cluster_interconnect.haip -init`, and `oifcfg getif` for which NIC is the cluster_interconnect.
~'; begin insert into notes values ('rac-haip-169-254.md', b); end;
/
declare b clob := q'~# "Half jumbo": the MTU mismatch that evicts a node while ping works (lab notes)

Symptom: an instance is evicted, a node is evicted or cannot rejoin, or the database waits on gc (global cache) events and loses blocks, often right
after a network change or a new switch. Every simple test looks fine: ping between the private IPs works.

Why: the private interconnect sends Cache Fusion blocks between instances over UDP. One 8 KB database
block plus headers does not fit in a 1500-byte packet, so it is sent as large datagrams. If the servers
use MTU 9000 (jumbo frames) but one switch port in the path is still at 1500, large packets are
silently dropped. Small packets, like a normal ping, still get through. That is why "ping works".
Half jumbo is worse than no jumbo: the MTU must be the same end to end, on every NIC and switch port.

Test it with the real packet size (Linux, MTU 9000: 9000 - 28 bytes of headers = 8972):
  ping -c 3 -M do -s 8972 <other node private IP>
"-M do" forbids splitting the packet. If this fails while a normal ping works, the path has a smaller MTU.
For MTU 1500 the same test is -s 1472.

Also check: the database statistics "gc cr blocks lost" and "gc current blocks lost" (they should stay near 0),
`netstat -s` for growing UDP "packet receive errors" and (when packets are fragmented) "packet reassembles failed",
and `ip link` MTU on both nodes. CSS heartbeats are small packets, so they often survive while big blocks are lost.
Fix: make the MTU identical on the whole private path (all 1500, or all 9000), then test again.
~'; begin insert into notes values ('rac-mtu-half-jumbo.md', b); end;
/
declare b clob := q'~# Rolling patch traps: binaries patched, database not (lab notes)

Symptom: a Release Update was applied "successfully" on all nodes, but a fix still does not work, or
dba_registry_sqlpatch does not show the new patch.

Why: a database RU has two parts. First the binaries in each Oracle home (node by node in a rolling
patch, so the cluster stays up). Then the SQL part inside the database, applied by datapatch. In RAC,
datapatch runs ONCE, after all nodes run the new binaries, with all PDBs open. If it is skipped, or its errors are missed, the
binaries are new and the dictionary is old.

Other traps:
- Not every patch is rolling. Read the patch README before you plan downtime.
- In-place patching changes the home you are running from. Out-of-place patching (prepare a new,
  already patched home, then switch) makes the downtime per node much shorter and gives an easy way back.
- Grid Infrastructure and database homes are separate homes (opatchauto can patch both in one run); check both with `opatch lspatches`.

Check after every patch:
  select con_id, patch_id, action, status, action_time from cdb_registry_sqlpatch order by action_time;
  (run in the root: cdb_ shows every container, dba_ only the one you are in)
  opatch lspatches   (in each home, on each node)
Status must be SUCCESS for the new patch in every container.
~'; begin insert into notes values ('rac-rolling-patch-datapatch.md', b); end;
/
declare b clob := q'~# Split brain: who survives when the interconnect breaks (lab notes, rac01/rac02)

Symptom: both nodes are up, but they can no longer hear each other on the private network. One node
reboots (or restarts its Clusterware stack) and the other keeps running.

Why: Clusterware (CSS) checks every node two ways.
- Network heartbeat over the private interconnect. If it is missing for longer than misscount
  (30 seconds by default on Linux), the cluster must act.
- Disk heartbeat to the voting files. If a node cannot write to the voting files for longer than
  disktimeout (200 seconds by default), it must leave.

The voting files decide who stays. A node must see MORE THAN HALF of the voting files, which is why the
count is odd: 1 (external redundancy), 3 (normal) or 5 (high) in an ASM disk group. When the network
splits a cluster into groups, the bigger group survives. In a 50/50 split (two nodes), the group with the
lowest node number usually survives, unless server weights (12.2 and later) say otherwise.

Since 11.2.0.2 a node usually tries a "rebootless restart" first: it stops the Clusterware stack
instead of rebooting the whole server, and only reboots if that does not work in time.

Where to look: the Clusterware alert log (alert.log under the Grid ADR home) for CRS-1607 / CRS-1609 /
CRS-1610 messages about the evicted node, the ocssd trace on that node, and `crsctl get css misscount`.
Do not raise misscount to "fix" evictions: find out why the heartbeat stopped.
~'; begin insert into notes values ('rac-split-brain-voting.md', b); end;
/
insert into note_chunks (name, chunk_id, chunk_text)
select n.name, jt.chunk_id, jt.chunk_data
from notes n, dbms_vector_chain.utl_to_chunks(n.body, json('{"by":"words","max":"220","overlap":"20","split":"recursively","normalize":"all"}')) c,
     json_table(c.column_value, '$' columns (chunk_id number path '$.chunk_id', chunk_data varchar2(4000) path '$.chunk_data')) jt;
update note_chunks set emb = vector_embedding(minilm using chunk_text as data);
commit;
create vector index note_chunks_vx on note_chunks (emb) organization neighbor partitions distance cosine;
select name, count(*) chunks from note_chunks group by name order by name;

-- Version 1 (kept for the video): sends only the 3 closest CHUNKS. It can get the right page cut in half.
create or replace function ask_chunks(q varchar2, model varchar2 default 'phi4-mini') return clob is
  ctx clob; src varchar2(400);
begin
  for r in (select name, chunk_text from note_chunks
            order by vector_distance(emb, vector_embedding(minilm using q as data), cosine) fetch first 3 rows only) loop
    ctx := ctx || '[' || r.name || '] ' || r.chunk_text || chr(10);
    if src is null or instr(src, r.name) = 0 then src := src || case when src is not null then ', ' end || r.name; end if;
  end loop;
  return dbms_vector_chain.utl_to_generate_text(
           'Answer the question using ONLY these notes. If the notes do not contain the answer, say "Not in my notes".' || chr(10) ||
           'Notes:' || chr(10) || ctx || 'Question: ' || q || chr(10) || 'Answer in at most 4 sentences.',
           json('{"provider":"ollama","host":"local","url":"http://localhost:11434/api/generate","model":"' || model || '","options":{"temperature":0}}'))
         || chr(10) || '-- source: ' || src;
end;
/

-- Version 2: find by chunk, answer from the WHOLE note.
create or replace function ask_notes(q varchar2, model varchar2 default 'phi4-mini') return clob is
  -- find by CHUNK, answer from the WHOLE note: the best 2 notes (by their closest chunk) go to the model
  ctx clob; src varchar2(400); best number;
begin
  for r in (select n.name, n.body, x.d
            from (select name, min(vector_distance(emb, vector_embedding(minilm using q as data), cosine)) d
                  from note_chunks group by name order by d fetch first 2 rows only) x
            join notes n on n.name = x.name order by x.d) loop
    if best is null then best := r.d; end if;
    if r.d < 0.6 and (r.d <= best + 0.08) then
      ctx := ctx || '=== note ' || r.name || chr(10) || r.body || chr(10);
      src := src || case when src is not null then ', ' end || r.name || ' (' || to_char(round(r.d,2),'0.99') || ')';
    end if;
  end loop;
  if ctx is null then
    return 'Not in my notes (closest match distance ' || to_char(round(best,2),'0.99') || '). I will not guess.';
  end if;
  return dbms_vector_chain.utl_to_generate_text(
           'Answer the question using ONLY these notes. Quote numbers exactly as written in the notes. ' ||
           'If the notes do not contain the answer, say "Not in my notes".' || chr(10) ||
           ctx || 'Question: ' || q || chr(10) || 'Answer in at most 4 sentences.',
           json('{"provider":"ollama","host":"local","url":"http://localhost:11434/api/generate","model":"' || model || '","options":{"temperature":0}}'))
         || chr(10) || '-- source: ' || src;
end;
/
