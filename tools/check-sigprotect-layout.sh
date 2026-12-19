#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
echo "=== does CONFIG_MODULE_SIG_PROTECT change struct module? ==="
grep -rn 'MODULE_SIG_PROTECT' "$G/kernel/module/"*.h "$G/kernel/module/"*.c "$G/include/linux/module.h" 2>/dev/null | head -12
echo
echo "=== struct module fields guarded by it ==="
grep -n -B3 -A6 'CONFIG_MODULE_SIG_PROTECT' "$G/kernel/module/internal.h" 2>/dev/null | head -30
echo
echo "=== how abi_symbollist.raw is expected ==="
sed -n '25,55p' "$G/kernel/module/Makefile"
echo
echo "=== candidate source lists ==="
ls "$G"/android/abi_gki_aarch64* 2>/dev/null | head -10
