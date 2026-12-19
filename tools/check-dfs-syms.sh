#!/usr/bin/env bash
set -u
T="$HOME/build/stock-abi/combined-all.symvers"
for s in debugfs_remove_recursive debugfs_lookup debugfs_remove dput dev_set_mtu; do
  line=$(grep -P "\t${s}\t" "$T" 2>/dev/null | head -1)
  printf '%-32s %s\n' "$s" "${line:-NOT-IN-DEVICE-TABLE}"
done
