#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
echo "=== rule for scripts/module.lds (6.6.118) ==="
grep -rn 'module.lds' "$G/scripts/Makefile" "$G/scripts/Makefile.build" "$G/Makefile" "$G/arch/arm64/kernel/Makefile" 2>/dev/null | head -15
echo
echo "=== in 6.6.57 tree ==="
grep -rn 'module.lds' "$HOME/build/gki-6.6.57/scripts/Makefile" "$HOME/build/gki-6.6.57/Makefile" 2>/dev/null | head -10
echo
echo "=== does out-gki (6.6.57) have it? ==="
ls -la "$HOME/build/out-gki/scripts/module.lds" 2>/dev/null || echo "out-gki: MISSING too"
echo
echo "=== .module.lds.cmd anywhere? ==="
ls -la "$HOME/build/out-6118/scripts/" 2>/dev/null | head -10
