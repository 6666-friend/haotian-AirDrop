#!/system/bin/sh
echo "=== dmesg wonder TX trace lens (unique)"
dmesg | grep -a 'Wonder TX trace' | awk '{for(i=1;i<=NF;i++) if($i=="len") print $(i+1)}' | sort | uniq -c | sort -rn | head -10
echo
echo "=== last TX traces"
dmesg | grep -a 'Wonder TX trace' | tail -6
echo
echo "=== wonder raw RX lens"
dmesg | grep -a 'Wonder raw REO RX' | awk '{for(i=1;i<=NF;i++) if($i=="len") print $(i+1)}' | sort | uniq -c | sort -rn | head -8
