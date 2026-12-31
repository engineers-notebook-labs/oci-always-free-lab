# gc buffer busy: two nodes fighting over the same block (lab notes)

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
