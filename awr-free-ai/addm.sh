#!/bin/bash
# addm.sh <begin_snap> <end_snap> <name> : run Oracle ADDM on the pair, save the full report, show its problems
cd ~/awr-lab && ./sys.sh sql/addm.sql "$1" "$2" > addm_$3.txt && ./sys.sh sql/addm_findings.sql
