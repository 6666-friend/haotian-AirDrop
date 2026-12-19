#!/system/bin/sh
# Bring up our provider + wonder, now that the donor firmware is in place.
echo "=== state before"
lsmod | grep -E '^wonder|^qca_cld3'

echo
echo "=== 1) swap to our qca_cld3"
rmmod qca_cld3_peach_v2 2>/dev/null
sleep 1
insmod /data/local/tmp/q.ko || { echo "insmod q failed"; exit 1; }
sleep 8
lsmod | grep qca_cld3

echo
echo "=== 2) wonder"
insmod /data/local/tmp/wonder.ko || echo "insmod wonder rc=$?"
sleep 2
lsmod | grep wonder || echo "no wonder"

echo
echo "=== 3) wonder0"
iw phy wonder interface add wonder0 type monitor 2>&1
ls /sys/class/net | grep -c wonder0

echo
echo "=== 4) cached settings (freq 5745 = 0x71 0x16)"
S="iw dev wonder0 vendor send 0x001a11"
printf '\010\000\001\000\161\026\000\000\006\000\002\000\002\000\000\000' | $S 0x1 -; echo "freq rc=$?"
printf '\010\000\001\000\000\000\000\000\030\000\002\000\005\000\001\000\001\000\000\000\012\000\002\000\252\273\314\335\356\377\000\000' | $S 0x2 -; echo "filter rc=$?"
printf '\010\000\001\000\002\000\000\000\006\000\002\000\002\000\000\000\010\000\003\000\001\000\000\000\005\000\004\000\001\000\000\000\005\000\005\000\004\000\000\000' | $S 0x3 -; echo "rate rc=$?"
printf '\007\000\001\000\103\116\000\000' | $S 0x4 -; echo "reg rc=$?"

echo
echo "=== 5) up"
ip link set wonder0 up 2>&1
echo "up rc=$?"
sleep 3
ls /sys/class/net | tr '\n' ' '
echo

echo "=== dmesg"
dmesg | grep -aE 'wt-init FAIL|Vendor init failed|wondertap|WonderTap|wonder0' | tail -15
