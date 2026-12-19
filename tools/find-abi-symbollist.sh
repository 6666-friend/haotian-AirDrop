#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
echo "=== who needs abi_symbollist.raw / gki_module_unprotected.h ==="
grep -rn 'abi_symbollist.raw\|gki_module_unprotected' "$G/kernel/module/" "$G/scripts/" 2>/dev/null | head -10
echo
echo "=== related config symbols ==="
grep -rn 'gki_module_unprotected\|GKI_MODULE' "$G/kernel/module/Kconfig" "$G/kernel/module/Makefile" 2>/dev/null | head -10
echo
echo "=== device config values ==="
grep -E 'TRIM_UNUSED_KSYMS|GKI_MODULE|MODULE_SIG_PROTECT|UNUSED_KSYMS' "$HOME/build/out-6118/.config" | head -10
