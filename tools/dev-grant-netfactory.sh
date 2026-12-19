#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== before: permission entry"
dumpsys package $P 2>/dev/null | grep -a -B2 -A2 'android.permission.NETWORK_FACTORY' | head -20
echo
echo "=== signatures"
dumpsys package $P 2>/dev/null | grep -aE 'signatures|apkSigningVersion|packageSignatures' | head -5
echo
echo "=== try pm grant"
pm grant $P android.permission.NETWORK_FACTORY 2>&1 | head -3
echo "rc=$?"
echo
echo "=== after"
dumpsys package $P 2>/dev/null | grep -a 'NETWORK_FACTORY' | head -5
