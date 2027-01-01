#!/bin/bash
# run_load.sh <load.sql> <sessions> <seconds> [same-row: yes|no]   -- snapshot, N sessions in parallel, snapshot
# AWRLAB password is read from ~/awrlab.pw (never on the command line)
L=$1; N=$2; S=$3; SAME=${4:-yes}
export ORACLE_HOME=/opt/oracle/product/26ai/dbhomeFree; export PATH=$ORACLE_HOME/bin:$PATH
SYS="sudo -u oracle env ORACLE_HOME=$ORACLE_HOME ORACLE_SID=FREE $ORACLE_HOME/bin/sqlplus -s / as sysdba"
b=$($SYS @$HOME/awr-lab/sql/snap.sql </dev/null | grep SNAP_ID); echo "begin $b  $(date +%T)"
for i in $(seq 1 $N); do
  k=1; [ "$SAME" = no ] && k=$i
  { echo "connect awrlab/\"$(cat ~/awrlab.pw)\"@localhost:1521/FREEPDB1"; echo "set verify off"; echo "@$HOME/awr-lab/sql/$L $S $k"; echo exit; } | sqlplus -s /nolog >/dev/null &
done
wait
e=$($SYS @$HOME/awr-lab/sql/snap.sql </dev/null | grep SNAP_ID); echo "end   $e  $(date +%T)"
