#!/system/bin/sh
echo "=== watch /proc/net/tcp6 for :2242 (8770) while the dialog probes"
i=0
while [ $i -lt 20 ]; do
	L=$(grep -a ':2242' /proc/net/tcp6 2>/dev/null)
	[ -n "$L" ] && { echo "[$i] $L"; }
	i=$((i+1))
	sleep 1
done
echo done
