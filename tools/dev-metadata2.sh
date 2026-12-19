#!/system/bin/sh
echo "=== /metadata/gsi tree"
ls -laR /metadata/gsi 2>&1 | head -40
echo
echo "=== all files >= 256K under /metadata"
find /metadata -type f -size +256k -exec ls -la {} \; 2>/dev/null | sort -k5 -n | tail -15
echo
echo "=== per-dir usage (K)"
for d in /metadata/*; do du -sk "$d" 2>/dev/null; done | sort -n | tail -15
