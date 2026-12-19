#!/system/bin/sh
echo "=== 00:09:58.0-58.99  (last 60 lines before the trampoline START)"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:09:58' | head -50
