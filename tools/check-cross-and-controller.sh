#!/usr/bin/env bash
echo "=== cross compilers available"
for c in aarch64-linux-gnu-gcc aarch64-linux-gnu-clang clang; do
	command -v $c >/dev/null && echo "have $c: $(command -v $c)" || echo "missing $c"
done
ls -d /usr/aarch64-linux-gnu 2>/dev/null && echo "have sysroot /usr/aarch64-linux-gnu"
echo
echo "=== controller.sh firmware fallback section"
sed -n '70,125p' /home/<user>/build/miairdrop-ref/module/controller.sh
