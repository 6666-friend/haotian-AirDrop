#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEV_BTF=/mnt/g/airdrop/artifacts/device/vmlinux.btf
CARRIER="$HOME/build/stock-abi/btfcarrier.o"

# device
[ -f "$CARRIER" ] || { cp "$HOME/build/probe-mod/probe57.ko" "$CARRIER"; "$CL/llvm-objcopy" --add-section .BTF="$DEV_BTF" "$CARRIER"; }
pahole -C module "$CARRIER" 2>/dev/null | sed -n '/taints/,$p' | head -30 > /tmp/dev.txt
echo "=== DEVICE (6.6.118 + ABK) tail of struct module ==="
cat /tmp/dev.txt

echo
echo "=== OUR 6.6.57 build tail ==="
pahole -C module "$HOME/build/out-vmlinux/vmlinux" 2>/dev/null | sed -n '/taints/,$p' | head -30 > /tmp/ours.txt
cat /tmp/ours.txt

echo
echo "=== diff ==="
diff /tmp/dev.txt /tmp/ours.txt && echo "(identical)"
