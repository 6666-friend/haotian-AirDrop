#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref || exit 1
echo "=== NetworkAgent in repo"
grep -rn 'NetworkAgent' --include=*.java --include=*.kt --include=*.md --include=*.cpp --include=*.h . 2>/dev/null | head -20
echo
echo "=== lsposed tree"
find lsposed -type f | head -30
