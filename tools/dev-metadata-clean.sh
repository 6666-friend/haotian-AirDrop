#!/system/bin/sh
# /metadata is 62M and 100% full; the only big files are DSU install logs from
# 2026-11-23 (userdata-destroying leftovers, not used by anything now).
# KSU preinit needs 16 KB there and currently sees 0 available.
echo "=== before"
df -h /metadata | tail -1

echo "=== delete DSU logs"
rm -f /metadata/gsi/dsu/miui_logcat.txt /metadata/gsi/dsu/miui_dmesg.txt
echo "rc=$?"

echo "=== after"
df -h /metadata | tail -1
ls -la /metadata/gsi/dsu/

echo
echo "=== ksud available?"
which ksud 2>/dev/null || ls -la /data/adb/ksud 2>/dev/null || echo "no ksud binary found"
