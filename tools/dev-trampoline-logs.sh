#!/system/bin/sh
echo "=== trampoline in logs (all)"
logcat -d -b all 2>/dev/null | grep -ai 'AirDropShareTrampoline' | tail -20
echo
echo "=== around 00:06:4x-5x, mishare lines"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:(4[0-9]|5[0-9])' | grep -aiE 'mishare|sharop|chooser' | head -30
echo
echo "=== mishare process alive?"
ps -A 2>/dev/null | grep -i mishare | head -5
