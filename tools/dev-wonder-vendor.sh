#!/system/bin/sh
# Wonder vendor smoke test. iw syntax: dev <dev> vendor <send|recv|recvbin> <oui> <subcmd> <data>
echo "=== GET_CAP (subcmd 8), recvbin"
iw dev wonder0 vendor recvbin 0x001a11 0x8 - 2>&1 | head -5
echo "rc=$?"
echo
echo "=== GET_IF_MAC_ADDR (subcmd 5), recv"
iw dev wonder0 vendor recv 0x001a11 0x5 - 2>&1 | head -5
echo "rc=$?"
echo
echo "=== dmesg wonder"
dmesg | grep -i wonder | tail -6
