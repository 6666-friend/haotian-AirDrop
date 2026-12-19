#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref || exit 1
echo "=== module/preinit"
ls -la module/preinit
echo
echo "=== preinit.conf"
cat module/preinit/preinit.conf
echo
echo "=== fw_select.c: header + key symbols"
head -40 module/preinit/fw_select.c
echo "..."
grep -nE 'wlanmdsp|amss|firmware|\.mbn|firmware_mnt|GUID|\.b00' module/preinit/fw_select.c | head -30
