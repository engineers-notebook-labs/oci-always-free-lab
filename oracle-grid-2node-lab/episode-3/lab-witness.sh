#!/bin/bash
# test resource: "running" means the flag file exists
FLAG=/var/run/lab.witness
case "$1" in
  start)      touch $FLAG ;;
  stop|clean) rm -f $FLAG ;;
  check)      [ -f $FLAG ] ;;
esac
