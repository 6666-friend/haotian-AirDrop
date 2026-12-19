# patches

上游补丁与协议参考，用于重建本项目的驱动改动。

| 文件 | 来源 | 说明 |
|---|---|---|
| `wlan-2026-12-13.patch` | [MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop) 仓库 `kernel/patches/wlan.patch`（release 2026.12.13.1 对应版本） | 对 qcacld/qca-wifi-host-cmn 的 Wonder/passthrough 补丁（含 `wonder_ast_override`、`wonder_rate_adaptation`）。原样保存，遵循其文件级许可证（GPL-2.0 / ISC） |
| `airdrop-protocol-spec.md` | [t4t5/owly](https://github.com/t4t5/owly) `docs/SPEC.md` | AirDrop 协议说明（/Discover、/Ask 两种格式、TLS、BLE 等），分析 iOS 12.5.8 的 Ask 问题时用到 |

## 本地相对上游的改动（tools/ 里的脚本）

1. `port-miairdrop-20261213.py` —— 从上面的 wlan.patch 移植 `wonder_ast_override`（dp_be_tx.c）
   与 rate adaptation（wlan_hdd_wondertap.c：rate mask 缓存、cap 0x81、init 接受 ra/amsdu/ampdu）。
   构建参数沿用 `WLAN_CTRL_NAME=wlan`、`WLAN_FEATURE_WONDER_PASSTHROUGH=y`。
2. `set-rate-adaptation-default.py` —— 把 `wonder_rate_adaptation` 默认值改成 true（haotian 必需：
   固定 VHT MCS9 的 v0 单播帧 iPad 不 ACK，必须让固件按 peer 做速率自适应）。
3. `cleanup-debug-prints.py` —— 去掉排查阶段加的临时打印。
4. wonder 消费端：`kernel/wonder/`（MiAirDrop）移植到 GKI 6.6，见 `docs/kernel-module-build.md`。

## 重建

源码树（WSL）与构建命令见 `docs/kernel-module-build.md`；`src-snapshot/`（未入 git）是
当前打过补丁的完整源码 tar.gz。
