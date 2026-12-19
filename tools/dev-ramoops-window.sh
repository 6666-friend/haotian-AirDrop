#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
sed -n '7800,7880p' "$L"
