#!/usr/bin/env bash
set -u
F="$HOME/build/abk-ref/data/android15/6.6.json"
echo "=== entry containing 6.6.118 ==="
sed -n '45,80p' "$F"
echo
echo "=== all distinct keys in this file ==="
python3 - "$F" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
print("type:", type(d).__name__)
if isinstance(d, dict):
    print("top keys:", list(d)[:10])
    for k, v in d.items():
        print(k, "->", type(v).__name__)
elif isinstance(d, list):
    print("len:", len(d))
    print("first item keys:", list(d[0]) if d else None)
    for item in d[-3:]:
        print(item)
PY
