#!/system/bin/sh
# Push the four cached settings as RAW BINARY on stdin.
# iw's hex-argument form is broken here ("00" already gives -EINVAL);
# `-` + stdin works, which is exactly what MiAirDrop's own netlink code does.
S="iw dev wonder0 vendor send 0x001a11"

printf '\010\000\001\000\141\026\000\000\006\000\002\000\002\000\000\000' \
	| $S 0x1 - 2>&1 | head -2
echo "freq   -> $?"

printf '\010\000\001\000\000\000\000\000\030\000\002\000\005\000\001\000\001\000\000\000\012\000\002\000\252\273\314\335\356\377\000\000' \
	| $S 0x2 - 2>&1 | head -2
echo "filter -> $?"

printf '\010\000\001\000\002\000\000\000\006\000\002\000\002\000\000\000\010\000\003\000\001\000\000\000\005\000\004\000\001\000\000\000\005\000\005\000\004\000\000\000' \
	| $S 0x3 - 2>&1 | head -2
echo "rate   -> $?"

printf '\007\000\001\000\103\116\000\000' \
	| $S 0x4 - 2>&1 | head -2
echo "reg    -> $?"

echo
echo "=== bring wonder0 up"
ip link set wonder0 up 2>&1
echo "up rc=$?"
sleep 3
echo
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== dmesg wonder"
dmesg | grep -iE 'wonder' | tail -10
