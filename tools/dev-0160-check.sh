#!/system/bin/sh
echo "=== AirDrop client / service"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:AirDrop(Client|Service)' | tail -20
echo "=== pkt rx lines"
logcat -d -b all 2>/dev/null | grep -a 'pkt rx' | head -6
echo "=== pkt tx lines"
logcat -d -b all 2>/dev/null | grep -a 'pkt tx' | head -4
echo "=== engine stats / stop"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | grep -aE 'STATISTICS|TX action|RX action' | tail -5
