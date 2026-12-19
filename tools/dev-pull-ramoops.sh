#!/system/bin/sh
echo "=== last 120 lines before reboot"
tail -n 120 /sys/fs/pstore/console-ramoops-0
