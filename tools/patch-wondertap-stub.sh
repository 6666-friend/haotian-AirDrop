#!/usr/bin/env bash
set -eu
F="$HOME/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c"

echo "=== current declaration ==="
grep -n 'cnss_set_vendor_wonder_priv_data' "$F" | head -5

if grep -q 'extern int cnss_set_vendor_wonder_priv_data' "$F"; then
  cp -n "$F" "$F.orig-airdrop" || true
  python3 - <<'PY'
import re, pathlib
p = pathlib.Path.home() / "build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c"
s = p.read_text()
old = "/* Target CNSS always returns zero, including component_add failure. */\nextern int cnss_set_vendor_wonder_priv_data(void *data);"
new = ("/* Target CNSS always returns zero, including component_add failure. */\n"
       "/* AirDrop: haotian's stock cnss2 does not export this hook (Xiaomi-only).\n"
       " * The vendor implementation is documented as always returning zero, so a\n"
       " * local no-op definition is equivalent for the provider publication path. */\n"
       "static int cnss_set_vendor_wonder_priv_data(void *data)\n"
       "{\n"
       "\t(void)data;\n"
       "\treturn 0;\n"
       "}")
if old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print("patched: extern -> static no-op")
else:
    print("PATTERN NOT FOUND")
PY
else
  echo "already patched"
fi

echo
echo "=== verify ==="
grep -n -A3 'static int cnss_set_vendor_wonder_priv_data' "$F" | head -12

echo
echo "=== disable CONFIG_DYNAMIC_DEBUG in our fragment ==="
FRAG="$HOME/build/fragments/99-qcacld-module.fragment"
grep -q 'DYNAMIC_DEBUG' "$FRAG" || printf '# CONFIG_DYNAMIC_DEBUG is not set\n' >> "$FRAG"
cat "$FRAG"
