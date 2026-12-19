#!/system/bin/sh
# Remove the temporary files this session created in /data/local/tmp.
# Safe to run repeatedly. Run with: adb shell su -c 'sh /data/local/tmp/dev-cleanup.sh'
set -u

echo "--- before:"
df -h /data | tail -1

rm -rf /data/local/tmp/stko
rm -f /data/local/tmp/allmods.tar
rm -f /data/local/tmp/dev-probe.sh /data/local/tmp/p2.sh \
      /data/local/tmp/ce.sh /data/local/tmp/ps.sh /data/local/tmp/ps2.sh \
      /data/local/tmp/cl.sh

echo "--- after:"
df -h /data | tail -1
echo "--- remaining in /data/local/tmp:"
ls -la /data/local/tmp
