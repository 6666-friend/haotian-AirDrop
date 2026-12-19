#!/system/bin/sh
L=/data/local/tmp/send_debug.log
echo "lines=$(wc -l < $L)"
echo "=== send attempt markers"
grep -aE 'AirDropClient|sendToDevice|/Ask|Discover OK|Ask timed' $L | tail -20
echo
echo "=== engine warnings/errors around that time"
grep -a 'XosEngine' $L | grep -aiE 'warn|error|not delivered|drop|fail' | tail -20
echo
echo "=== engine stats"
grep -aE 'XosEngine.*(STATISTICS|TX action|RX action|not delivered|A-MSDU)' $L | tail -10
