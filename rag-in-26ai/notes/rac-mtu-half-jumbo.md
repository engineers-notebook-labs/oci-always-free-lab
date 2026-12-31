# "Half jumbo": the MTU mismatch that evicts a node while ping works (lab notes)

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
