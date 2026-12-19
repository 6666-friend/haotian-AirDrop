#!/usr/bin/env bash
D=/home/<user>/build/miresolver/dump8.txt
N=$(grep -a -n "Class descriptor  : 'Lcom/android/intentresolver/ChooserActivityStubImpl;'" "$D" | head -1 | cut -d: -f1)
echo "class line=$N"
[ -n "$N" ] && sed -n "${N},$((N+160))p" "$D"
