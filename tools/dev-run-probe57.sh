#!/system/bin/sh
# Controlled ABI test: load only the 6.6.57-built probe and report.
echo "=== uptime before ==="
cat /proc/uptime
echo
echo "=== module info ==="
ls -la /data/local/tmp/probe57.ko
echo
echo "=== insmod ==="
insmod /data/local/tmp/probe57.ko
echo "rc=$?"
sleep 2
echo
echo "=== lsmod ==="
lsmod | grep -w airdrop_probe || echo "(not listed)"
echo
echo "=== dmesg related ==="
dmesg | grep -i -E 'airdrop_probe|airdrop-probe|module_layout|disagrees|Unknown symbol' | tail -10
echo
echo "=== uptime after ==="
cat /proc/uptime
