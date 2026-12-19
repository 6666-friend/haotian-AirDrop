#!/system/bin/sh
echo "=== the real WLAN firmware blob"
ls -la /data/vendor/firmware/ 2>/dev/null | head -10
echo
F=/data/vendor/firmware/wlanmdsp.mbn
if [ -f "$F" ]; then
  echo "size: $(stat -c %s $F) bytes"
  echo "--- version strings"
  strings -a "$F" | grep -m5 -E 'WLAN\.GNG|WLAN\.' 
  echo "--- feature keywords"
  for k in passthru passthrough wonder wondertap AWDL awdl nan; do
    printf "  %-12s %s\n" "$k" "$(strings -a "$F" | grep -ci "$k")"
  done
else
  echo "missing $F"
fi
echo
echo "=== modem / fw partition hints"
ls /firmware/image 2>/dev/null | head -10
getprop | grep -iE 'wlan.*ver|firmware' | head -5
