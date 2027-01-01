#!/bin/bash
# extract.sh <begin_snap> <end_snap> : the ~30-line AWR summary we give the AI
cd ~/awr-lab && ./sys.sh sql/awr_extract.sql "$1" "$2"
