#!/usr/bin/env bash
# Combine the firmware module with the XOS bridge, injectrc and our kmods,
# using MiAirDrop's release binaries for the userspace part.
set -eu
M=/mnt/g/airdrop/fw-module
REL=/tmp/mad

mkdir -p "$M/bin" "$M/kmod"

echo "=== copy userspace bits from the release"
cp -f "$REL/bin/xos_bridge" "$M/bin/xos_bridge"
cp -f "$REL/bin/injectrc" "$M/bin/injectrc"
cp -f "$REL/xos.rc" "$M/xos.rc"
cp -f "$REL/controller.sh" "$M/controller.sh"
cp -f "$REL/service.sh" "$M/service.sh"
ls -la "$M/bin" "$M/xos.rc" "$M/controller.sh" "$M/service.sh"

echo "=== copy our kmods"
cp -f /home/<user>/build/ko-out/qca_cld3_peach_v2.ko "$M/kmod/qca_cld3_peach_v2.ko"
cp -f /home/<user>/build/ko-out/wonder.ko "$M/kmod/wonder.ko"
ls -la "$M/kmod"

echo "=== adapt xos.rc path"
sed -i "s#/data/adb/modules/miairdrop_peach_fw/bin/xos_bridge#/data/adb/modules/haotian_peach_fw/bin/xos_bridge#" "$M/xos.rc"
sed -i "s/^service miairdrop_xos /service haotian_xos /" "$M/xos.rc"
cat "$M/xos.rc"

echo "=== sepolicy.rule (add MiShare lookup rule)"
if ! grep -q platform_app_36 "$M/sepolicy.rule"; then
	cat >> "$M/sepolicy.rule" <<'EOF'
# MiShare (platform_app_36) looks up the XOS Binder, labeled default_android_service.
allow platform_app_36 default_android_service service_manager find
EOF
fi
cat "$M/sepolicy.rule"
