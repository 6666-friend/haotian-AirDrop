#!/system/bin/sh
echo "=== avc denials kernel->adb this boot"
logcat -d -b all 2>/dev/null | grep -a 'avc.*denied' | grep -a 'adb_data_file' | tail -5
echo "count: $(logcat -d -b all 2>/dev/null | grep -ac 'adb_data_file')"
echo
echo "=== kernfs warn trace (first one)"
N=$(dmesg | grep -a -n 'WARNING: CPU' | head -1 | cut -d: -f1)
[ -n "$N" ] && dmesg | sed -n "$((N)),$((N+30))p" | grep -aE 'Call trace|kernfs|sysfs|comm|backtrace|----' | head -12
echo
echo "=== who requested what at 5.84s (busybox)"
dmesg | awk '/5\.84/' | grep -a 'CPU: 7 PID: 1970' | head -3
