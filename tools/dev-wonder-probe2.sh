#!/system/bin/sh
# Isolate WHERE the -EINVAL comes from: empty data vs hex-arg vs raw binary stdin.
B=$(dmesg | wc -l)
run() {
	echo "--- $1"
	shift
	"$@" 2>&1 | head -2
	echo
}
echo "=== 1) empty payload via stdin (GET_MAC 0x5)"
printf '' | iw dev wonder0 vendor send 0x001a11 0x5 - 2>&1 | head -2
echo
echo "=== 2) 1-byte payload as hex arg (GET_MAC 0x5)"
iw dev wonder0 vendor send 0x001a11 0x5 00 2>&1 | head -2
echo
echo "=== 3) SET_FREQ payload as raw binary via stdin"
printf '\010\000\001\000\141\026\000\000\006\000\002\000\002\000\000\000' \
	| iw dev wonder0 vendor send 0x001a11 0x1 - 2>&1 | head -2
echo
echo "=== new kernel lines"
dmesg | tail -n +$((B+1)) | grep -vE 'KernelSU|audit' | head -10
