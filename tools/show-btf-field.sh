#!/usr/bin/env bash
set -u
H="$HOME/build/gki-6.6.57/include/linux/module.h"
echo "=== BTF-related fields in struct module ==="
grep -n -B4 -A4 'btf' "$H" | head -50
echo
echo "=== all #ifdef inside the struct ==="
awk '/^struct module \{/,/^\};/' "$H" | grep -n '#if\|#endif\|#else' | head -20
