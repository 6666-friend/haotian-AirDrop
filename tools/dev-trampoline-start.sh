#!/system/bin/sh
echo "=== activity starts around 00:06:38-45"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:(3[5-9]|4[0-5])' | grep -aiE 'ActivityTaskManager|START u0|sharop|mishare|SecurityException|Permission' | head -30
echo
echo "=== all START lines mentioning sharop in buffer"
logcat -d -b all 2>/dev/null | grep -a 'START u0' | grep -aiE 'sharop|mishare' | tail -10
echo
echo "=== event buffer for mishare"
logcat -d -b events 2>/dev/null | grep -aiE 'sharop|mishare' | tail -20
