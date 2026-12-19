#!/system/bin/sh
echo "=== logcat around 23:56:36.9 (all tags)"
logcat -d -b all 2>/dev/null | grep -aE '12-18 23:56:3[5-8]' | grep -aiE 'NetworkAgent|network_agent|connectivity|netd|avc|denied|Permission|SecurityException|xos0|registerNetwork' | head -40
echo
echo "=== avc denials around 23:56-23:58"
logcat -d -b all 2>/dev/null | grep -aE '12-18 23:5[6-8]' | grep -ai 'avc:.*denied' | head -20
echo
echo "=== dmesg avc (recent)"
dmesg | grep -a 'avc:' | tail -20
