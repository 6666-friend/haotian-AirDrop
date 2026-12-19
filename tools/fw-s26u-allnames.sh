#!/usr/bin/env bash
W="$HOME/build/fw-s26u"
cd "$W"
7z l -ba modem.bin 2>/dev/null | awk '{for(i=6;i<=NF;i++) printf "%s ", $i; print ""}' > /tmp/modem-list.txt
echo "=== entry count: $(wc -l < /tmp/modem-list.txt)"
echo
echo "=== all unique top-level paths under image/"
grep -o 'image/[^ ]*' /tmp/modem-list.txt | cut -d/ -f1-2 | sort -u
echo
echo "=== names containing wl / wcn / gsi / q6 / adsp"
grep -iE 'wl|wcn|gsi|q6|adsp|wlan' /tmp/modem-list.txt | head -20
echo
echo "=== sizes (largest 12)"
7z l -ba modem.bin 2>/dev/null | sort -k4 -n -r | head -12 | awk '{print $4, $NF}'
