#!/usr/bin/env bash
set -u
CARRIER="$HOME/build/stock-abi/btfcarrier.o"

pahole -C module "$CARRIER" 2>/dev/null | sed -n '/struct module {/,$p' > /tmp/dev_full.txt
pahole -C module "$HOME/build/out-vmlinux/vmlinux" 2>/dev/null | sed -n '/struct module {/,$p' > /tmp/our_full.txt

echo "=== device lines: $(wc -l < /tmp/dev_full.txt)  ours: $(wc -l < /tmp/our_full.txt) ==="
echo
echo "=== full diff ==="
diff /tmp/dev_full.txt /tmp/our_full.txt && echo "(struct module IDENTICAL)"
echo
echo "=== tail 30 lines of device struct (to see source_list) ==="
tail -30 /tmp/dev_full.txt
