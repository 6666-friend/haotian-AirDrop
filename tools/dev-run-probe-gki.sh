#!/system/bin/sh
echo "=== uptime before ==="
cat /proc/uptime
echo "=== insmod probe_gki ==="
insmod /data/local/tmp/probe_gki.ko
echo "rc=$?"
sleep 2
echo "=== lsmod ==="
lsmod | grep -w airdrop_probe || echo "(not listed)"
echo "=== dmesg ==="
dmesg | grep -i -E 'airdrop_probe|airdrop-probe|disagrees|Unknown symbol' | tail -8
echo "=== uptime after ==="
cat /proc/uptime
