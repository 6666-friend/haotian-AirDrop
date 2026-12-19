#!/system/bin/sh
echo "=== /vendor/firmware (wlan-ish)"
ls -la /vendor/firmware 2>/dev/null | grep -iE 'amss|bdwlan|wlan|qca' | head -20
echo
echo "=== /vendor/firmware/wlan/qca_cld"
ls -la /vendor/firmware/wlan/qca_cld/ 2>/dev/null
echo
echo "=== peach_v2 dir"
ls -la /vendor/firmware/wlan/qca_cld/peach_v2/ 2>/dev/null | head -20
echo
echo "=== FW version strings"
for f in /vendor/firmware/amss20.bin /vendor/firmware/wlan/qca_cld/peach_v2/amss20.bin; do
  [ -f "$f" ] && { echo "-- $f"; strings -a "$f" | grep -m3 -E 'WLAN\.GNG|WLAN\.' ; }
done
echo
echo "=== does the stock FW mention passthru / wonder?"
FW=$(ls /vendor/firmware/amss20.bin 2>/dev/null || ls /vendor/firmware/wlan/qca_cld/peach_v2/*.bin 2>/dev/null | head -1)
echo "scanning: $FW"
[ -n "$FW" ] && for k in passthru passthrough wonder wondertap; do
  printf "  %-12s %s\n" "$k" "$(strings -a "$FW" | grep -ci "$k")"
done
