#!/usr/bin/env bash
W="$HOME/build/fw-ap"
echo "=== workdir"
ls -la "$W" 2>/dev/null
echo
echo "=== disk"
df -h "$W" | tail -1
echo
echo "=== running procs"
ps -eo pid,etime,cmd | grep -E 'simg2img|lz4|lpunpack|debugfs' | grep -v grep | head -5
