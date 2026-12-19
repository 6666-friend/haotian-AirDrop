# airdrop — haotian（小米 15 Pro）AirDrop 适配项目

目标：让 `haotian`（小米 15 Pro / `2410DPN6CC` / SM8750 / HyperOS 4 / Android 17 / 内核 `6.6.118-android15-8`）用上系统原版"小米互传 ↔ Apple 设备（AirDrop）"。

路线：**MiAirDrop 架构移植**（实现 `com.domestic.xoscomm.IDomesticXOsComm/default` + Wonder/PASSTHRU 驱动栈），不重写前端 APK。

---

## 目录结构

```
G:\airdrop\
├── dist\            成品（安装包 + 校验和）：haotian_peach_fw-1.0.0.zip、chooserfix.apk
├── fw-module\       KernelSU 模块源码（controller/preinit/firmware/kmod/bin）
├── m2-chooser\      相册分享面板修复 LSPosed 模块源码（含 build.ps1）
├── src-snapshot\    驱动源码快照（wlan-popsicle / wonder-6.6 / MiAirDrop 参考）
├── docs\            文档（交接 §1–§33、构建手册、工具索引）
├── tools\           本地脚本（构建、诊断、补丁、生成）
├── artifacts\       构建产物、设备拉取物（APK/固件/日志）
├── materials\       下载的 ROM/固件包（SAMFW 包、Payload Dumper、候选固件）
└── legacy\          早期 bring-up 产物（m1-stub、probes、probe-mod）
```

> 源码快照的原始构建树在 WSL：`/home/<user>/build/{wlan-popsicle,wonder-6.6,gki-6.6.57,superproject,out-gki}`；
> 成品和校验见 `dist\`，完整清单见 `docs\INVENTORY.md`。

| 文件 | 用途 |
|---|---|
| `docs\HANDOVER-2026-12-13.md` | **★ 最新交接**：设备事实、已完成的驱动构建、明天怎么测、风险与回滚 |
| `docs\kernel-module-build.md` | **★ 内核模块构建手册**：GKI 6.6.57 基准、CRC 表三步法、wonder 移植、错误对照表 |
| `docs\tools-index.md` | `tools\` 下 70+ 脚本的分类索引（哪些是主线、哪些可删） |
| `docs\haotian-airdrop-adaptation-plan.zh-CN.md` | 可行性分析 + 分层判定 + WBS + 里程碑 + 风险 |
| `docs\firmware-extract-checklist.zh-CN.md` | 固件包提取 `amss20.bin` 与三层校验清单（WSL2） |
| `docs\airdrop-study-notes.zh-CN.md` | 两个参考仓库（houji-airdrop / MiAirDrop）的研读笔记 |
| `docs\build-env-status.md` | 构建环境状态（2026-12-12，部分已被新交接取代） |
| `docs\c3-verification.md` | NetworkAgent 代注册（C3）验证记录 —— 基于 Android 15，需在 Android 17 上复核 |
| `tools\extract-amss20.sh` | 一键从 fastboot/OTA 包提取 WLAN 固件并记账 |
| `tools\scan_dex.py` / `scan_dex2.py` | 扫 MiShare dex 找出 XOS/AirDrop 相关类名、日志、门控字符串 |
| `probes\probe-haotian*.sh` | 7 个只读探测脚本（机型/驱动/固件/APK/KSU/LSPosed） |
| `artifacts\mishare.apk` | 本机 `com.miui.mishare.connectivity` 5.5.0 dump |
| `artifacts\build\qca_cld3_peach_v2.ko` | **★ 自编译 WLAN 驱动**（20.5 MB，**已在真机验证可用**） |
| `artifacts\build\wonder.ko` | **★ 自编译 Wonder 消费者驱动**（0.1 MB，已移植到 6.6，待接 provider） |
| `artifacts\device\` | 从设备拉下的原厂模块（399 个，用于生成 CRC 表） |

---

## 当前进度

| 阶段 | 状态 |
|---|---|
| 参考仓库研读 | ✅ |
| 实机事实基线 | ✅ |
| 可行性判定 + WBS | ✅ |
| 固件提取清单与脚本 | ✅ 待拿到 17/18 系固件包后执行 |
| 应用层接缝（M1 桩 / C1 / C2 / C3） | ✅ 在 Android 15 上验证；**Android 17 上需复核** |
| WLAN 驱动编译（`qca_cld3_peach_v2.ko`） | ✅ 已编译，ABI 交叉验证通过 |
| Wonder 消费者（`wonder.ko`） | ✅ 已移植到 6.6 并编译 |
| **WLAN 驱动实机跑通** | ✅ **2026-12-13 14:10**：probe → 固件 → `wiphy_register` → `iw scan` 全部正常，零 WARN |
| **Wonder provider 绑定** | ✅ **2026-12-13 14:16**：绕开 DT/component，直接 `wondertap_provider_get()`；`wonder` wiphy 已注册 |
| wonder 接口创建 | ✅ `iw phy wonder interface add wonder0 type monitor` 可行；四条 vendor 设置也能推入 |
| **kCFI 原型漂移** | ✅ **15:10**：`pld_pcie_uevent` 的 `enum`→`unsigned int`，FW 异常不再 panic |
| wonder0 `up` | ✅ **12-18 23:30**：换成 S26U 固件后 `up rc=0`，`wondertap0` 出现（交接 §19） |
| 固件替换模块（KSU preinit） | ✅ preinit 生效；模块加 `sepolicy.rule`（kernel 域 search `adb_data_file`）+ 固件路径 `firmware/peach/`（交接 §18/§19） |
| S26U 固件提取 | ✅（EROFS，`lpunpack.py` + WSL erofs，交接 §17） |
| S26U 固件模块 | ✅ `haotian_peach_fw-1.0.0.zip`（10 MB，固件+kmod+xos_bridge+controller） |
| Wi-Fi 换驱动后可用 | ✅ **12-19 00:00**：qcacld 编译补 `WLAN_CTRL_NAME=wlan`（生成 `/dev/wlan`），HAL 能重启（交接 §21） |
| XOS 服务 | ✅ **12-19 00:00**：`injectrc` + `xos.rc` 开机拉起，`service check .../default` found；`pm grant NETWORK_FACTORY`（交接 §22） |
| 自动加载 / 持久化 | ✅ 模块 0.8.0：开机自动 insmod qcacld+wonder、`wonder_enable=1`、起 XOS（controller.sh） |
| **实际传输** | ✅ **12-19 16:30**（iOS 26 的 iPhone/iPad）：**发送、接收都正常**。根因是旧移植缺 MiAirDrop 的 `wonder_ast_override` + `wonder_rate_adaptation`（交接 §31） |

## 下一步

1. **旧 iPad（iPadOS 12.5.8）**：手机→iPad 卡在 `/Ask` 无回应（iPad 收到 TCP 但无应用层回包），
   怀疑 iOS 12 的 AirDrop 太老；**iOS 26 已验证一切正常**（交接 §31.4）
2. **MIUI 分享面板（已修）**：AirDrop Chooser Fix LSPosed 模块
   （`m2-chooser/lsposed/out/chooserfix.apk`，scope `com.android.intentresolver`）——
   相册分享 →「与 Apple 设备互传」现在直接进 `AirDropShareDialogActivity`（交接 §33）
3. 收尾：模块成品 `haotian_peach_fw-1.0.0.zip`（含 README、`wonder_rate_adaptation=Y` 默认、
   诊断打印已清）；当前手机运行 v0.17.0，1.0.0 已装待重启生效


---

## 关键常量（判定用）

| 名称 | 值 |
|---|---|
| 已验证可用的 `amss20.bin` sha256 | `71fc5c2eb2df048b6c4b494564cfbef730db879a3d8b4426c31ad23b5d448860` |
| 已验证可用的 `regdb_xiaomi.bin` sha256 | `f3806be1cf67999b4ed4ecf19b4adfb5d53d8a8f1091d349e86b0952f65e80bb` |
| 本机原厂 `amss20.bin` | `90e365a5…` / `WLAN.GNG.1.0.c2-00047-…-1.92400.35.10` |
| 本机 host driver | `qca_cld3_peach_v2` `5.2.1.119O`，vermagic `6.6.57-android15-8-4k` |
| 服务名 | `com.domestic.xoscomm.IDomesticXOsComm/default` |
| 目标信道 | 149（5745 MHz），与当前 STA 同信道 |

## 参考

- https://github.com/ha0xin/houji-airdrop （小米 14，主线 owly-xos）
- https://github.com/wxxsfxyzm/MiAirDrop （小米 17 Pro Max，Wonder + OWL）
- https://github.com/seemoo-lab/owl （AWDL 开源源码）
- https://github.com/t4t5/owly （Rust AWDL）

## 红线

- 不写 `boot` / `modem` / `firmware_mnt` / `super` 分区
- 固件只走 `/sys/module/firmware_class/parameters/path` 覆盖加载
- 驱动只做运行期 `insmod`，失败立刻回原厂 ko
- `artifacts\mishare.apk` 与从固件里拆出的 blobs 不随任何产物分发

## 许可证

本项目整体以 **GNU General Public License v3.0** 发布，见 [`LICENSE`](LICENSE)——与上游
[MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop) 一致（其 `LICENSE` 同为 GPL-3.0）。

| 部分 | 来源 | 许可 |
|---|---|---|
| `fw-module/`（模块脚本）、`m2-chooser/`（本项目的 LSPosed 模块） | 本项目，参照 MiAirDrop | GPL-3.0 |
| `patches/wlan-2026-12-13.patch` | MiAirDrop `kernel/patches/wlan.patch`（原样） | 被改文件的许可：GPL-2.0 / ISC |
| `patches/airdrop-protocol-spec.md` | [t4t5/owly](https://github.com/t4t5/owly) `docs/SPEC.md` | 见其仓库（文档，仅作参考引用） |
| Wonder 驱动、XOS 引擎/服务、`injectrc`（二进制或源码快照，**未入 git**） | AOSP `kernel/common` → MiAirDrop；MiAirDrop release | GPL-2.0（wonder）、GPL-3.0（xos_bridge / module）、injectrc 自身许可 |
| 闭源固件（`amss20.bin` 等）、MiShare APK | Xiaomi / Apple 设备原厂 | 不随仓库分发；校验见 `fw-module/BLOBS.sha256` |

上游 MiAirDrop 的各目录许可声明见其 README：`module/`/`xos_bridge/`/`xos_engine/`/`lsposed/`
为 GPL-3.0，`kernel/wonder/` 为 GPL-2.0，`kernel/patches/` 同被改文件。
本仓库只包含本项目自己的脚本/文档/源码以及 MiAirDrop 的参考补丁，未包含任何 Xiaomi 闭源源码或二进制。
