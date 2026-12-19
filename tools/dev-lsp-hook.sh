#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== NETWORK_FACTORY grant state"
dumpsys package $P 2>/dev/null | grep -a 'NETWORK_FACTORY' | head -5
echo
echo "=== LSPosed module config"
ls -la /data/adb/lspd/config/ 2>/dev/null
echo
echo "=== hook logs (stub)"
logcat -d -b all 2>/dev/null | grep -aiE 'AirDropWonderStub|wonderstub|\[C3\]|\[C1\]|adopted external' | tail -20
echo
echo "=== lspd running?"
getprop | grep -iE 'lspd|lsposed' | head -8
ps -A 2>/dev/null | grep -iE 'lspd|lsposed' | head -5
