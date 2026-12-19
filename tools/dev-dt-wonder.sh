#!/system/bin/sh
echo "=== does the live DT have the wonder provider node?"
for p in /proc/device-tree/soc/qcom,cnss-vendor-wlan-wonder /proc/device-tree/soc/qcom,cnss-peach-v2; do
  if [ -e "$p" ]; then echo "  FOUND $p"; else echo "  missing $p"; fi
done
echo
echo "=== cnss / wlan nodes under /proc/device-tree/soc"
ls /proc/device-tree/soc | grep -iE 'cnss|wlan|qcom,wlan' 
echo
echo "=== wonder module params (modinfo of pushed ko)"
modinfo /data/local/tmp/wonder.ko 2>/dev/null | head -8
echo
echo "=== any component / wonder platform devices"
ls /sys/bus/platform/devices | grep -iE 'wonder|cnss' 
