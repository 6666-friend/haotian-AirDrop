# 项目文件与源码清单

更新：2026-12-19 17:00（v1.0.0 成品整理）

## 顶层目录

| 目录 | 文件数 / 大小 | 说明 |
|---|---|---|
| `dist\` | 4 / 9.6 MB | **成品**：模块 zip、LSPosed apk、SHA256SUMS、安装说明 |
| `fw-module\` | 28 / 29.5 MB | KernelSU 模块**源码**（KernelSU 安装包由 `tools/build-fw-module.py` 生成） |
| `m2-chooser\` | 27 / 0.1 MB | 相册分享面板修复的 LSPosed 模块**源码**+APK |
| `src-snapshot\` | 3 / 46.9 MB | 驱动源码快照 tar.gz（wlan-popsicle / wonder-6.6 / MiAirDrop 参考） |
| `docs\` | 12 / 0.2 MB | 文档（交接、清单、构建手册、工具索引等） |
| `tools\` | 792 / 453.8 MB | 本地脚本与构建工具（`tools\bin` 是 Android SDK/工具） |
| `artifacts\` | 86 / 1,178.7 MB | 构建产物、从设备拉取的文件、日志、MiAirDrop release 等 |
| `materials\` | 40 / 23.1 GB | 下载的 ROM/固件包（SAMFW 包、Payload Dumper、候选固件）—— 可删/可移走 |
| `legacy\` | 168 / 6.5 MB | 早期 bring-up 产物（`m1-stub`、`probes`、`probe-mod`） |

## 1. 成品（dist\）

| 文件 | 大小 | sha256 |
|---|---|---|
| `haotian_peach_fw-1.0.0.zip` | 10,083,351 | `79dc2381d42952afba9b1f3fb591bf6bf49b4fcb42332bf5da6fb0c830a31204` |
| `chooserfix.apk` | 12,755 | `06204a51375ebb3fdde9f3bcf190a453926703b4f03da3a05a4d817adcffec0b` |
| `SHA256SUMS.txt` | — | 上面两行的校验文件 |
| `README.txt` | — | 安装步骤 + 已知限制 |

成品与 `artifacts\fw-module\haotian_peach_fw-1.0.0.zip`、`m2-chooser\lsposed\out\chooserfix.apk` 同源。

## 2. 模块源码（fw-module\）

| 路径 | 说明 |
|---|---|
| `module.prop` | KernelSU 模块元数据（id `haotian_peach_fw`，v1.0.0/100） |
| `customize.sh` / `post-fs-data.sh` / `service.sh` | KernelSU 安装/启动脚本；post-fs-data 会 chcon 固件并生成 INI |
| `controller.sh` | 开机后：停 Wi-Fi HAL → 卸载原厂 WLAN → 加载本模块 qcacld → 加载 wonder → `wonder_enable=1` → `pm grant NETWORK_FACTORY` → injectrc + 启动 XOS 服务。失败时回退原厂驱动并禁用模块 |
| `config.sh` | MODID / FIRMWARE_DIR / FW_STATE / KERNEL_BASE / STOCK_WLAN_KO / PACKAGE / INSTANCE |
| `xos.rc` | init 服务 `haotian_xos`（`bin/xos_bridge --serve builtin`，`seclabel u:r:ksu:s0`） |
| `sepolicy.rule` | 2 条 SELinux allow（kernel 域访问 /data/adb；platform_app_36 的 service_manager） |
| `preinit/` | `preinit.conf` + `fw_select*.c` + 编译好的 `bin/fw_select`：开机 preinit 选固件，失败回退原厂 |
| `bin/xos_bridge` / `bin/injectrc` | MiAirDrop release 的 XOS Binder 服务 / init rc 注入器（二进制） |
| `firmware/` | `peach/amss20.bin`（MiAirDrop 固件 blob）、`peach/regdb_xiaomi.bin`、`peach/aux_ucode20.elf`、`peach/phy_ucode20.elf`、bdwlan.elf*、qdss cfg 等 |
| `kmod/qca_cld3_peach_v2.ko` | 编译好的 WLAN 驱动（源码见 src-snapshot 的 wlan-popsicle） |
| `kmod/wonder.ko` | 编译好的 Wonder 消费驱动（源码见 src-snapshot 的 wonder-6.6） |
| `README.md` | 模块说明（安装/可选 LSPosed 模块/已知限制） |

## 3. LSPosed 源码（m2-chooser\）

| 路径 | 说明 |
|---|---|
| `lsposed\src\airdrop\haotian\chooser\Hook.java` | hook `com.android.intentresolver.ChooserActivityStubImpl.checkStartGalleryActivity`：目标是 `AirDropShareTrampolineActivity` 时改走 `onTargetSelected` |
| `lsposed\AndroidManifest.xml` | 模块清单（`airdrop.haotian.chooser`，xposedmodule，scope `com.android.intentresolver`） |
| `lsposed\build.ps1` | javac + d8 + aapt2 + zipalign + apksigner 构建脚本 |
| `lsposed\stubs\` | 编译用的 Xposed API 编译桩 |
| `lsposed\out\chooserfix.apk` | 编译产物（12.5 KB） |
| `keystore\debug.keystore` | debug 签名 keystore |

## 4. 源码快照（src-snapshot\）

| 文件 | 大小 | sha256 | 来源（WSL） |
|---|---|---|---|
| `wlan-popsicle-src.tar.gz` | 48.7 MB | `410149188bdc44f4b41baf15394a5d0ca03a2c52618db25c93eb2280550cad84` | `~/build/wlan-popsicle`（qcacld-3.0 + qca-wifi-host-cmn，已打补丁、清理调试打印） |
| `wonder-6.6-src.tar.gz` | 42 KB | `7a3344ef00b96cb3bbd75ca7d5d96f1b1a78ea5f8fac3d9329573bc8bf270a85` | `~/build/wonder-6.6` |
| `miairdrop-ref-src.tar.gz` | 524 KB | `3a30b5f906c329b3b38a701731813d053ebc76bf366555726caaf9d2b2ef8852` | `~/build/miairdrop-ref`（MiAirDrop 仓库检出的参考） |

> tar 包已排除 `.o/.cmd/.ko/.mod/.a/.symvers` 等构建产物。WSL 里还有构建树：
> `gki-6.6.57`（1.8G，内核基准）、`superproject`（7.9G，prebuilts）、`out-gki`（2G，编译输出）、
> `ko-out`（363M，编译好的 ko/debug）。
> 另：`miresolver`（93M，MiIntentResolver dex dump）、`mishare-dex`（15M，MiShare dex 提取）
> 也是分析用的工作目录。

## 5. 关键补丁与构建脚本（tools\）

| 脚本 | 作用 |
|---|---|
| `rebuild-qcacld-incremental.sh` / `rebuild-qcacld-chipname.sh` | 增量/全量编译 qca_cld3（含 `WLAN_CTRL_NAME=wlan`、`CONFIG_WONDER_PASSTHROUGH`、`CONFIG_DEBUG_INFO_BTF_MODULES`） |
| `build-wonder.sh` | 编译 wonder.ko（`KBUILD_EXTRA_SYMBOLS` 指向 qcacld 的 Module.symvers） |
| `build-fw-module.py` | 打包 KernelSU 模块 zip（编译 fw_select、收 firmware/bin/kmod） |
| `port-miairdrop-20261213.py` | 把 MiAirDrop 2026-12-13 版 wlan.patch 的两处改动移植到本地 wlan-popsicle 源码（`wonder_ast_override` + rate adaptation cap 0x81） |
| `cleanup-debug-prints.py` | 去掉本轮排查时加的临时打印（保留 MiAirDrop 自带诊断与移植修复） |
| `set-rate-adaptation-default.py` | 把 `wonder_rate_adaptation` 默认值改为 true（haotian 必需） |
| `pack-source-snapshots.sh` | 生成 `src-snapshot\*.tar.gz` |
| `patch-wonder-*.py` / `patch-*.py` / `dev-*.sh` / `show-*.sh` | 本轮/历次诊断、补丁、验证脚本（完整分类见 `docs\tools-index.md`） |

关键的 MiAirDrop 参考补丁：`artifacts\wlan-new.patch`（2026-12-13 版 `kernel/patches/wlan.patch` 原样），
以及 `artifacts\MiAirDrop-2026.12.13.1.zip`（release 原件）。

## 6. 文档（docs\）

| 文件 | 说明 |
|---|---|
| `HANDOVER-2026-12-13.md` | **主交接**，§1–§33（设备事实、驱动移植、每一步调试、最终根因与修复、成品） |
| `HANDOVER-2026-12-12.md` | 前一天的交接 |
| `kernel-module-build.md` | 内核模块构建手册（GKI 6.6.57 基准、CRC 表、wonder 移植、错误对照） |
| `tools-index.md` | tools 下脚本的分类索引 |
| `airdrop-study-notes.zh-CN.md` | MiAirDrop / houji-airdrop 研读笔记 |
| `haotian-airdrop-adaptation-plan.zh-CN.md` | 可行性与 WBS |
| `firmware-extract-checklist.zh-CN.md` / `firmware-inventory.md` / `samsung-firmware-unpack.md` / `xiaomi18-artifacts-findings.md` | 固件与产物相关 |
| `build-env-status.md` / `c3-verification.md` | 早期环境与 C3 验证记录 |
| **`INVENTORY.md`** | 本文件 |

## 7. 其他

- `artifacts\device\`（约 900 MB）：从设备/APK 拉取的 dex、APK、库、模块等（含闭源物料，勿外传）。
- `artifacts\fw-module\`：历次模块 zip（0.2.0 … 1.0.0）。
- `artifacts\build\`、`build-6118\`：自编译 ko 副本（20.5 MB）。
- `artifacts\hongkong18\`：18 系列固件相关。
- `materials\`（23 GB，可删）：SAMFW 原始包（19 GB）、Payload Dumper（3.9 GB）、候选固件（`candidates\`），
  以及一个历史误放的临时目录。
- `legacy\`：`m1-stub`（早期 LSPosed 桩 / netagent / 反编译代码）、`probes`、`probe-mod`。
  注意：`legacy\m1-stub\keystore` 已复制到 `m2-chooser\keystore`，`m2-chooser\lsposed\build.ps1` 已改到新路径。
- 旧的 `tools` 脚本里有少量仍写死 `G:\airdrop\candidates` / `G:\airdrop\m1-stub` 路径的（已归档到 materials / legacy），
  需要时改路径即可。

## 8. 当前状态（设备）

- 手机（haotian，USB `<serial>`）当前运行模块 **v0.17.0**；`haotian_peach_fw-1.0.0.zip` 已 `ksud module install`
  到 modules_update，**重启后生效**（功能与 0.17.0 相同，仅 README 更新）。
- LSPosed 模块 `airdrop.haotian.chooser` 已安装并启用（用户确认相册入口可用）。
- iOS 26 的 iPhone/iPad：发送/接收都正常。iPadOS 12.5.8：只能收（手机→iPad `/Ask` 无响应，未解决）。

## 9. 脱敏约定

仓库里的**设备**标识已替换为占位符：`<serial>`（手机序列号）、`<phone-ip>`、`<wifi-ssid>`、
`<ssid>`、`<ipad-mac>` / `<ipad-mac-hex>`、`<ap-bssid>`、`<mac>`、`<iPad>`（对端设备名）。
想对照原值请查本地未入库的 `materials/` 或原始 log。

**路径里的用户名不再写死**，脚本可以直接运行：
- shell：`$HOME/build/...`（`tools/*.sh`）；Windows 用户目录用 `$WINHOME`（默认
  `/mnt/c/Users/${WINUSER:-$USER}`，可按需 `export WINUSER=<你的 Windows 用户名>`）
- python：`Path.home()` / `os.path.expanduser("~/...")`
- 文档：写成 `~/build/...`

协议常量（AWDL BSSID `00:25:00:ff:94:73`、示例 `aa:bb:cc:dd:ee:ff`、广播 `ff:ff:…`）保留。
