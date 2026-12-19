#!/system/bin/sh
echo "=== /metadata df"
df -h /metadata 2>&1
echo
echo "=== contents"
ls -la /metadata 2>&1
echo
echo "=== biggest under /metadata"
du -a /metadata 2>/dev/null | sort -n | tail -20
echo
echo "=== mounts"
mount | grep -i metadata
