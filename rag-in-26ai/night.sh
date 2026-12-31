#!/bin/bash
# Create "the night": session A changes order 1 and never commits, session B tries to change the same order and waits.
. ~/rag-lab/env.sh >/dev/null 2>&1
read -rsp "RAGLAB password: " P; echo
C="connect raglab/\"$P\"@localhost:1521/FREEPDB1"
( printf '%s\nupdate orders set status = '"'"'PACKED'"'"' where id = 1;\nexec dbms_session.sleep(900)\nrollback;\nexit\n' "$C" | sqlplus -s /nolog >/dev/null ) &
sleep 3
( printf '%s\nupdate orders set status = '"'"'SHIPPED'"'"' where id = 1;\nrollback;\nexit\n' "$C" | sqlplus -s /nolog >/dev/null ) &
sleep 2
echo "session A: changed order 1, did not commit (holds the row for 15 minutes)"
echo "session B: tries to change order 1 too ... and waits"
