#!/system/bin/sh
OURS=/data/local/tmp/q.ko
STOCK=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
WONDER=/data/local/tmp/wonder.ko

echo "=== current state ==="
lsmod | grep -w qca_cld3_peach_v2 || echo "(no wlan driver loaded)"

echo
echo "=== insmod ours ==="
insmod "$OURS"
echo "rc=$?"
sleep 6

echo
echo "=== lsmod ==="
lsmod | grep -w qca_cld3_peach_v2 || echo "(NOT loaded)"

echo
echo "=== wlan interfaces ==="
ip -o link show 2>/dev/null | awk -F': ' '{print "  " $2}' | grep -i -E 'wlan|p2p' || echo "  (none)"

echo
echo "=== dmesg: probe result ==="
dmesg | grep -i -E 'qca_cld3|wlan_hdd|hdd_context|firmware: loading|cnss:.*probe|wlan.*ready' | tail -20

echo
echo "=== try wonder ==="
insmod "$WONDER"
echo "wonder rc=$?"
sleep 2
lsmod | grep -w wonder || echo "(wonder not loaded)"
dmesg | grep -i wonder | tail -12
