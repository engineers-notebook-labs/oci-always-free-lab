# Split brain: who survives when the interconnect breaks (lab notes, rac01/rac02)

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
