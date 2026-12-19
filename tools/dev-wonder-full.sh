#!/system/bin/sh
# Full sequence: our qca_cld3 -> wonder -> wonder0 -> cached settings -> up.
# NOTE freq 5745 = 0x1671, so the payload byte is 0x71 ("\161"), not 0x61.
STOCK=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko

echo "=== 1) swap in our qca_cld3"
rmmod qca_cld3_peach_v2 2>/dev/null
sleep 1
insmod /data/local/tmp/q.ko || { echo "insmod q failed"; exit 1; }
sleep 7
lsmod | grep -c qca_cld3

echo
echo "=== 2) load wonder"
insmod /data/local/tmp/wonder.ko || echo "insmod wonder rc=$?"
sleep 2
lsmod | grep wonder || echo "no wonder"

echo
echo "=== 3) create wonder0"
iw phy wonder interface add wonder0 type monitor 2>&1
ls /sys/class/net | grep -c wonder0

echo
echo "=== 4) push cached settings (freq=5745 -> 0x1671)"
S="iw dev wonder0 vendor send 0x001a11"
printf '\010\000\001\000\161\026\000\000\006\000\002\000\002\000\000\000' | $S 0x1 - ; echo "freq rc=$?"
printf '\010\000\001\000\000\000\000\000\030\000\002\000\005\000\001\000\001\000\000\000\012\000\002\000\252\273\314\335\356\377\000\000' | $S 0x2 - ; echo "filter rc=$?"
printf '\010\000\001\000\002\000\000\000\006\000\002\000\002\000\000\000\010\000\003\000\001\000\000\000\005\000\004\000\001\000\000\000\005\000\005\000\004\000\000\000' | $S 0x3 - ; echo "rate rc=$?"
printf '\007\000\001\000\103\116\000\000' | $S 0x4 - ; echo "reg rc=$?"

echo
echo "=== 5) bring wonder0 up"
ip link set wonder0 up 2>&1
echo "up rc=$?"
# grab the trace immediately: the follow-up teardown can panic the kernel
dmesg | grep -aE 'wt-init FAIL|Vendor init failed|wondertap.*(failed|-14)' | tail -5
sync
sleep 4
echo
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== dmesg wonder / wondertap"
dmesg | grep -iE 'wonder|passthru' | tail -14
