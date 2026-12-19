#!/usr/bin/env python3
from pathlib import Path

p = Path("/mnt/g/airdrop/docs/tools-index.md")
t = p.read_text(encoding="utf-8")
if "2026-12-18/19" in t:
    print("already appended")
    raise SystemExit(0)
t += """

## 2026-12-18/19 新增（固件模块 / XOS / 传输调试）

固件与模块：
- `fw-module-restructure.sh`、`fw-module-add-xos.sh`、`fw-module-adapt-xos.py`、
  `fw-module-bump-050.sh`、`fw-module-bump-060.sh`、`fw-module-bump-080.sh`、
  `fw-module-swap-mirain-drop-fw.sh`、`build-fw-module.py`（打包 bin/ kmod/ firmware/）
- `patch-qcacld-wlanctrl.sh`（加 `WLAN_CTRL_NAME=wlan` → /dev/wlan）
- `patch-wonder-pn-raw.py`（PN-error 帧 raw 交付）

设备侧诊断：
- `dev-verify-fw.sh`、`dev-fw-*.sh`、`dev-postboot.sh`、`dev-seapp.sh`、`dev-mishare-*.sh`
- `dev-xos-state.sh`、`dev-xos-verify.sh`、`dev-verify-060.sh`、`dev-verify-050*.sh`
- `dev-try-airdrop.sh`、`dev-test-send-070*.sh`、`dev-test-send-080*.sh`、
  `dev-watch-8770.sh`、`dev-ble-logs.sh`、`dev-bleadv-all.sh`、`dev-recv-*.sh`
- `dev-airdrop-diag*.sh`、`dev-awdl-logs.sh`、`dev-trampoline-*.sh`、`dev-chooser-*.sh`
- `dev-070-*.sh`、`dev-080-*.sh`

源码/二进制分析：
- `show-*.sh`（读 qcacld/wonder 源码片段）、`disasm-wifi-state*.sh`、
  `read-hal-strings.py`、`axml-dump.py`、`axml-dump2.py`、`cmp-*.sh`、
  `list-qcacld-builds.sh`、`grep-*.sh`、`dev-halstr*.sh`
"""
p.write_text(t, encoding="utf-8")
print("appended")
