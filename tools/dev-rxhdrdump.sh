#!/system/bin/sh
echo "=== raw RX hdr dumps"
dmesg | grep -a 'Wonder raw RX hdr' | tail -8
echo "=== recent Wonder raw lines"
dmesg | grep -a 'Wonder raw' | tail -10
echo "=== engine station/peer logs"
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine' | tail -8
