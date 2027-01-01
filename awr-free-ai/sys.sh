#!/bin/bash
# sys.sh <file.sql> [arg1] [arg2] : run a SQL file as SYSDBA inside FREEPDB1 (the Free database's PDB)
export ORACLE_HOME=/opt/oracle/product/26ai/dbhomeFree
{ echo "alter session set container = FREEPDB1;"; echo "set feedback off verify off"
  [ -n "$2" ] && echo "define 1=$2"; [ -n "$3" ] && echo "define 2=$3"
  tr -d '\r' < "$1"; echo; echo exit; } |
  sudo -u oracle env ORACLE_HOME=$ORACLE_HOME ORACLE_SID=FREE $ORACLE_HOME/bin/sqlplus -s / as sysdba | grep -v '^Session altered'
