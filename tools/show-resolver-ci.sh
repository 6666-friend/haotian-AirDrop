#!/usr/bin/env bash
D=/home/<user>/build/miresolver/dump8.txt
grep -a -n "ChooserActivityStubImpl;'" "$D" | head -5
echo "---"
grep -a -n "ChooserActivityStubImpl" "$D" | grep -a "Class descriptor" | head -3
