# Oracle Grid Infrastructure: two-node cluster at home (19c → 26ai → 19c)

Command files for the three-part video series on **The Engineer's Notebook** (YouTube):

| Folder | Episode |
|---|---|
| [episode-1](episode-1) | **Two Nodes**: build a two-node Oracle 19c Grid Infrastructure cluster on one PC (VMware), then power off one node and see who answers |
| [episode-2](episode-2) | **Replace the Engine**: rolling upgrade of the cluster from 19c to 26ai |
| [episode-3](episode-3) | **The Way Back**: downgrade from 26ai back to 19c |

Start with `commands.txt` in each folder. Run the steps in that order.

**Learning lab only, not for production.** Each node has 3 GB of memory (Oracle asks for 8 GB), the 19c steps use the 19.3 base release without patches, and the firewall is off inside one PC. For real systems, follow Oracle's documentation and use current Release Updates.

- Replace `<PASSWORD>` and the other placeholders with your own values. Delete `grid.rsp` after the installation.
- All addresses are private lab addresses (192.168.x.x) and the names are fictional.
- There is no database in this series: only the cluster layer (Clusterware and ASM).

Independent channel, not affiliated with or endorsed by Oracle. Oracle is a trademark of Oracle and/or its affiliates.
