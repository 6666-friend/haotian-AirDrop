#!/system/bin/sh
echo "=== set wonder_enable=1"
echo 1 > /proc/sys/net/wonder/wonder_enable
cat /proc/sys/net/wonder/wonder_enable
echo
echo "=== XOS service?"
service list 2>/dev/null | grep -i xos
dumpsys -l 2>/dev/null | grep -iE 'xoscomm|domestic' | head -5
echo
echo "=== mishare package"
pm path com.miui.mishare.connectivity 2>/dev/null
echo
echo "=== interface state"
ip -o link show wondertap0 2>/dev/null | head -1
