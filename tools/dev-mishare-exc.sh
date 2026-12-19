#!/system/bin/sh
echo "=== exceptions / warnings from mishare pid around the tap"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:(3[5-9]|4[0-9])' | grep -aE '25205' | grep -aiE 'exception|error|fail|finish|watchdog|die' | head -30
echo
echo "=== AndroidRuntime / crash around"
logcat -d -b all 2>/dev/null | grep -aiE 'FATAL EXCEPTION|AndroidRuntime' | grep -aE '00:0[5-7]' | head -10
echo
echo "=== crash buffer"
logcat -d -b crash 2>/dev/null | tail -20
