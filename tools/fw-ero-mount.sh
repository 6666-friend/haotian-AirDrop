#!/usr/bin/env bash
# Mount the EROFS vendor.img via the WSL kernel (needs erofs module), or fall
# back to erofs-utils.
set -u
PASS="${WSLPW:-}"
V="$HOME/build/fw-ap/vendor.img"
M=/mnt/ero

su_do() { echo "$PASS" | sudo -S -p '' "$@" 2>&1; }

echo "=== vendor.img present?"
ls -la "$V" 2>/dev/null || { echo "missing"; exit 1; }

echo
echo "=== can we get root?"
su_do id | head -2

echo
echo "=== is the erofs module available in this WSL kernel?"
su_do modprobe erofs | head -3
ls /lib/modules/$(uname -r)/kernel/fs/erofs 2>/dev/null || echo "(no erofs module dir)"

echo
echo "=== try loop mount"
su_do mkdir -p "$M" | head -2
if su_do mount -o loop,ro "$V" "$M" >/dev/null 2>&1; then
	echo "mounted OK"
	ls "$M" | head -10
	echo "--- /firmware:"
	ls -la "$M/firmware" 2>/dev/null | head -30
else
	echo "mount failed (kernel has no erofs?)"
	su_do mount -o loop,ro "$V" "$M" 2>&1 | head -3
fi
