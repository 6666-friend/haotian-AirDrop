# haotian AirDrop

让小米 15 Pro（`haotian` / `2410DPN6CC` / SM8750 / HyperOS 4 / Android 17 / 内核 `6.6.118-android15-8`）
通过**系统原版「小米互传」**与 Apple 设备进行 AirDrop 互传。

项目采用 [MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop) 的架构：不修改、不重签名
MiShare APK，只补齐原厂缺失的 Wonder/PASSTHRU 驱动栈、WLAN 固件和 XOS 系统服务。

## 基本原理

AirDrop 依赖 Apple 的 AWDL（Apple Wireless Direct Link）无线调度协议。Android 没有现成的
AWDL 接口，因此需要自建一条二层链路，让原版互传的 mDNS 发现与 TLS/HTTP 传输跑在上面。

小米 15 Pro 的原版互传已经内置 AirDrop 客户端，缺少的是下层能力：

- 原厂 WLAN 驱动 `qca_cld3_peach_v2` 没有 Wonder/PASSTHRU provider；
- 系统没有 Wonder consumer（`wonder.ko`）及其 `wonder_enable` 开关；
- 原厂 WLAN 固件不含 passthru 功能。

本项目补齐这三层，MiShare 前端与 AirDrop 应用层协议保持不变。

```
小米互传 MiShare（原版 APK，未修改）
        │ Binder：com.domestic.xoscomm.IDomesticXOsComm/default
        │ start / stop / status
        ▼
xos_bridge（XOS Binder 服务，由 init 托管）
        ▼
xos_engine（基于 OWL 的 AWDL 引擎）
        │ mDNS 发现、TLS/HTTP 传输；xos0 二层虚拟接口
        ▼
Wonder 驱动栈
  wonder.ko             consumer，提供 wonder0 / wondertap0 接口
  qca_cld3_peach_v2.ko  provider，提供 PASSTHRU / wondertap 能力
        ▼
支持 PASSTHRU 的 WLAN 固件（amss20.bin）
        ▼
iPhone / Mac 的 awdl0
```

各层职责：

- **MiShare**：分享入口、发现界面，以及 AirDrop 的应用层协议（mDNS、TLS、
  `/Discover` → `/Ask` → `/Upload`）。
- **xos_bridge**：实现 MiShare 绑定的 Binder 接口，管理 AWDL 会话的生命周期。
- **xos_engine**：AWDL 协议本身（时钟同步、主节点选举、信道调度、帧封装），并通过
  `xos0` 提供二层接口。
- **Wonder**：内核侧提供 monitor/raw 接口与硬件 PASSTHRU，完成收发、聚合与速率控制。
- **固件**：决定硬件是否具备 passthru 与硬件聚合能力。

## 仓库结构

| 路径 | 内容 |
|---|---|
| `fw-module/` | KernelSU 模块源码：`controller.sh` 驱动切换与启动流程、`preinit/` 固件选择与回退、`sepolicy.rule`、`xos.rc` |
| `m2-chooser/` | 可选 LSPosed 模块源码：修复相册分享面板中「与 Apple 设备互传」入口 |
| `patches/` | 上游 WLAN 补丁与 AirDrop 协议参考资料 |
| `docs/` | 设计、构建与内核模块移植文档 |
| `tools/` | 构建、诊断与补丁脚本 |

固件、驱动 `.ko`、`xos_bridge`/`injectrc` 等闭源二进制，以及 `dist/` 成品均由
`.gitignore` 排除，不随仓库分发。

## 安装与使用

1. 将 KernelSU 模块（`haotian_peach_fw-*.zip`）安装到 KernelSU 并重启。
   需要支持 module preinit 的 KernelSU（官方 v3.3.1 不支持）。
2. 开机后由 `controller.sh` 自动加载驱动、Wonder 与 XOS 服务，并授予 MiShare
   `NETWORK_FACTORY` 权限。
3. 发送：在分享面板中选择「与 Apple 设备互传」。相册入口需额外安装
   `m2-chooser` 对应的 LSPosed 模块，作用域勾选 `com.android.intentresolver`。
4. 接收：在小米互传中打开「与 Apple 设备互传」。

原理与运行机制的更多说明见 [`docs/`](docs/)、[`fw-module/README.md`](fw-module/README.md)。

## 兼容性

- iOS/iPadOS 26 的 iPhone/iPad：发送、接收均正常。
- iPadOS 12.5.8：iPad → 手机可用；手机 → iPad 的 `/Ask` 无响应（旧系统 AirDrop 实现过旧）。

## 参考

- [wxxsfxyzm/MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop) — Wonder + OWL，本项目的架构来源
- [ha0xin/houji-airdrop](https://github.com/ha0xin/houji-airdrop) — 小米 14，owly-xos
- [seemoo-lab/owl](https://github.com/seemoo-lab/owl) — AWDL 开源源码
- [t4t5/owly](https://github.com/t4t5/owly) — Rust AWDL 实现

## 设计约束

- 不写 `boot` / `modem` / `firmware_mnt` / `super` 分区；
- 固件仅通过 `/sys/module/firmware_class/parameters/path` 覆盖加载；
- 驱动只在运行期 `insmod`，失败立即恢复原厂 `.ko`；
- MiShare APK 与从固件拆出的 blobs 不随任何产物分发。

## 许可证

本项目整体以 **GPL-3.0** 发布，见 [`LICENSE`](LICENSE)，与上游 MiAirDrop 一致。

| 部分 | 来源 | 许可 |
|---|---|---|
| `fw-module/`、`m2-chooser/` | 本项目（参照 MiAirDrop） | GPL-3.0 |
| `patches/wlan-2026-12-13.patch` | MiAirDrop `kernel/patches/wlan.patch` | 被改文件许可：GPL-2.0 / ISC |
| `patches/airdrop-protocol-spec.md` | [t4t5/owly](https://github.com/t4t5/owly) `docs/SPEC.md` | 见其仓库 |
| Wonder 驱动、XOS 引擎/服务、`injectrc` | AOSP `kernel/common` → MiAirDrop 等 | GPL-2.0 / GPL-3.0 等 |

闭源固件（`amss20.bin` 等）与 MiShare APK 归 Xiaomi / Apple 所有，不随仓库分发。
