#!/system/bin/sh
echo "=== small TX frames (SYN) with peer id"
dmesg | grep -a 'Wonder TX trace' | grep -aE 'len (9[0-9]|1[0-2][0-9])$' | head -20
echo
echo "=== unique peer ids in TX trace"
dmesg | grep -a 'Wonder TX trace' | awk '{for(i=1;i<=NF;i++) if($i=="peer") print $(i+1)}' | sort | uniq -c
echo
echo "=== wonder raw RX/Pn"
dmesg | grep -aE 'Wonder raw|PN error|raw PN' | tail -10
