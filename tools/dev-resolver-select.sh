#!/system/bin/sh
echo "=== logs 00:09:54-00:09:59.2 (chooser/input)"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:09:5[4-9]' | grep -aiE 'ResolverActivity|Chooser|startSelected|MIUIInput|uiautomator|input' | head -40
