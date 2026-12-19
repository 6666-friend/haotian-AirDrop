# 给 `haotian`（小米 15 Pro）适配 AirDrop — 可行性分析与实施计划

> 依据：本机已连接 ADB（`<serial>`）+ root，我在设备上做了 7 轮只读探测（未改动任何系统状态）。
> 对照工程：[ha0xin/houji-airdrop](https://github.com/ha0xin/houji-airdrop)（小米 14，主线 `owly-xos`）、[wxxsfxyzm/MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop)（小米 17 Pro Max）。
> 本文所有「已验证」项都可用附录 A 的脚本复现；标「推断」的是我从证据推出的结论，需要实验确认。

---

## 0. 结论先行

**能适配，而且路线明确：按 MiAirDrop 的架构做（复用小米自己的 Wonder/PASSTHRU 体系），但不能直接刷它的模块——三处硬差异必须重做：驱动 provider、Wonder consumer（6.6）、固件候选。**

| 结论 | 说明 |
|---|---|
| ✅ 顶层不用改 | 本机 `MIShare 5.5.0`（`versionCode 50500`，targetSdk 36）**dex 里就有完整的 XOS/AirDrop 客户端**：`Lcom/domestic/xoscomm/IDomesticXOsComm;`、`com/xiaomi/sharop/awdl/AwdlManager`、`AirDropClient/Server/Peer`、`airdrop_apple_device_*` 资源、`/proc/sys/net/wonder/wonder_enable`。**不需要改 APK、不需要重签名** |
| ❌ 驱动 provider 缺失 | `qca_cld3_peach_v2.ko`（20.4 MB，`5.2.1.119O`）里 **`passthru` 出现 0 次、`wonder` 0 次、`hdd_pt_*` 0 个**。设备树的 `qcom,cnss-peach` 下也没有 wonder provider 节点 → **必须自己编译带 PASSTHRU/Wonder provider 的驱动** |
| ❌ Wonder consumer 缺失 | 无 `/proc/sys/net/wonder`、无 `wonder` 符号 → 需从 AOSP wonder driver 移植到本机 **6.6.118**（MiAirDrop 是 6.12，直接套不上） |
| ❌ 现有固件不含 passthru | `/vendor/firmware_mnt/image/peach/amss20.bin`（6,930,496 B，`WLAN.GNG.1.0.c2-00047-...-1.92400.35.10`）里 `wire506 / passthru / wonder` 全为 0 → 需候选固件（小米 18 系 / S26U 的 `peach/amss20.bin`），**通过 `firmware_class.path` 覆盖加载，不刷分区** |
| ⚠️ KernelSU 3.3.1 无 module preinit | `ksud 3.3.1 (uapi: 5)`，`ksud --help` 无 `preinit`，只有 `post-fs-data / services / initrc / sepolicy / insmod`。MiAirDrop 的 `fw_select.c` 依赖 preinit → **回退方案要重写** |
| ✅ 其余条件齐备 | KernelSU root（`u:r:ksu:s0`）+ LSPosed v2.2.1（Zygisk）+ SELinux `Enforcing` + 可用 `ksud sepolicy` / `ksud initrc` |
| 📐 工作量 | 主线（驱动+consumer+engine+bridge+模块）单人 **8–12 周**；若 MiCode 恰好发布本机 WLAN 源且 patch 冲突小，可压到 **3–4 周** |

**一句话**：haotian 和 MiAirDrop 的目标机（17 Pro Max）**用的是同一个驱动家族 `qca_cld3_peach_v2`、同一套 `peach/` 固件布局**，所以"芯片层"不是问题；真正的工作量在**内核版本（6.6 vs 6.12）+ 缺失的 PASSTHRU provider 补丁**。

---

## 0.5 M1 实测结果（2026-12-12，已完成）→ 详见 [`m1-stub/RESULTS.md`](../m1-stub/RESULTS.md)

用桩 AIDL 服务 + LSPosed 绕过 wonder 后，**接缝已实证打通**：

```
AwdlServiceClient: Got service via getService(): com.domestic.xoscomm.IDomesticXOsComm/default
AwdlServiceClient: XOS service bound successfully
AwdlServiceClient: calling XOSService.startDomestXOsComm, chan=149, attempt=1
XosStub: START uid=10129 channel=149 token=true          ← 真调用，信道硬编码 149
XosStub: STOP  uid=10129
```

新发现三条硬约束，直接改变架构判断：

| # | 约束 | 后果 |
|---|---|---|
| **C1** | 必须存在 `/proc/sys/net/wonder/wonder_enable` == `1`：MiShare 的 `c()` 先查它，**比 AIDL 更靠前** | **只做 AIDL 服务不够**，必须有真实/等效的 Wonder consumer |
| **C2** | `start` 后 **3000 ms** 内 `xos0` 必须出现且 up，否则 fail-closed → 立刻 `stop` | houji 冷启动 3.16 s **会超时**；守护进程需预热 + 提前 ready + 同步建接口 |
| **C3** | `xos0` 必须注册成 Android Network（NetworkAgent），而 MiShare 缺 `NETWORK_FACTORY`（`signature\|role\|module`）→ `SecurityException` | **必须由我们的高权限守护进程代注册**，或 hook 掉；这是新增的工作项 |

附带确认：**"外部 xos0"模式可用**——不实现 AIDL、只让 `xos0` up，MiShare 会认作"外部托管"并跳过 `start/stop`（日志 `xos0 is up externally — using without binder`），但同样卡在 C3。

---

## 1. 实机事实清单（已验证）

| 项目 | 值 | 来源 |
|---|---|---|
| 机型 | 小米 15 Pro，`ro.product.device=haotian`，`model=2410DPN6CC` | `getprop` |
| 平台 | `SM8750`（骁龙 8 Elite），`ro.board.platform=sun` | `getprop` |
| 系统 | HyperOS 4，`OS4.0.0.19.XOBCNXM`，Android 17（SDK 37），`ro.miui.ui.version.name=V816` | `getprop` |
| 内核 | `6.6.118-android15-8-gb9cc6ec16bc8-abogki536571621-4k` | `uname -r` |
| Root | KernelSU，`id` → `uid=0 context=u:r:ksu:s0`；`ksud 3.3.1 (uapi: 5)` | `su -c id`、`ksud -V` |
| SELinux | `Enforcing` | `getenforce` |
| LSPosed | `zygisk_lsposed` v2.2.1 (7912)，ZyngiskKSU 在，`/data/adb/lspd` 存在 | 模块 `module.prop` |
| 已装模块 | AdGuardHome / Eclipse / LuminPro / mountify / playintegrityfix / tricky_store / zygisk_lsposed / zygisksu / … | `ls /data/adb/modules` |
| WLAN 驱动 | `ro.hardware.wlan.chip=qca_cld3_peach_v2`，已加载，`vendor.wlan.driver.version=5.2.1.119O`，`vermagic 6.6.57-android15-8-4k` | `getprop`、`modinfo` |
| 驱动能力 | `passthru`=0 次、`wonder`=0 次、无 `hdd_pt_*`；`/sys/module/qca_cld3_peach_v2/parameters` 只有 12 个原始参数（无 `pt_*`/`wonder_*`） | `grep -a`、`ls parameters` |
| Wonder 栈 | 无 `/proc/sys/net/wonder`，`/sys/bus/platform/drivers` 只有 `cnss2` | 探测 |
| 设备树 | `soc/qcom,cnss-peach@b0000000`（`compatible=qcom,cnss-peach`），**无 wonder master/provider 节点** | `/proc/device-tree` |
| 固件 | `/vendor/firmware_mnt/image/peach/{amss.bin, amss20.bin, bdwlan.e01..e40, regdb_xiaomi.bin, phy_ucode*.elf}`；`amss20.bin` sha256 `90e365a5…`，`regdb_xiaomi.bin` sha256 `6d6e4dbf…` | `sha256sum` |
| 固件版本串 | `WLAN.GNG.1.0.c2-00047-QCAGNGSWPL_V1.0_V2.0_SILICONZ-1.92400.35.10` | `grep -a` |
| 固件 passthru 标记 | `wire506/passthru/wonder/xos/awdl` 全为 0 | `grep -a -c` |
| 互传 APK | `com.miui.mishare.connectivity` 5.5.0（`50500`），`UPDATED_SYSTEM_APP`，15.1 MB | `dumpsys package` |
| APK 内 XOS 客户端 | `classes.dex` 命中 `IDomesticXOsComm`、`com/domestic/xoscomm`、`startDomestXOsComm` | 解包 dex 字符串扫描 |
| APK 内 AirDrop 实现 | `AwdlManager`、`AirDropClient`、`AirDropServer`、`AirDropPeer`、`AirDropConfig`、`XOSNetworkAgent`、`Raw mDNS browser`、`5GHz STA connected while AWDL is active`、`/proc/sys/net/wonder/wonder_enable`、`XOS not available on this device` | 同上 |
| 公开组件 | `com.xiaomi.sharop.AirDropShareTrampolineActivity`（分享跳板）；无 launcher 入口、无独立 AirDrop 设置 Activity | `dumpsys package` |
| 当前 Wi-Fi | `<wifi-ssid>`，**5745 MHz（信道 149）**，11ax，1200 Mbps | `cmd wifi status` |
| 监管域 | `country 00`，`5735–5835 @ 80 MHz` 可用（passive scan） | `iw reg get` |

> **信道 149 的巧合很有价值**：手机 STA 已在 5745 MHz，AWDL 也固定 149 → 共存时**不需要 MCC 跨信道**，冲突面最小。这是 haotian 相对 17 Pro Max 的一个小优势。

---

## 2. 与两个参考项目的差异矩阵

| 维度 | houji-airdrop（小米 14） | MiAirDrop（17 Pro Max） | **haotian（本机）** | 影响 |
|---|---|---|---|---|
| 内核 | 6.1.x-android14-11 | 6.12.69-android16-6.12 | **6.6.118-android15-8** | 两边的 `.ko` 都不能用；wonder 需 6.6 API 适配 |
| WLAN 驱动 | `qca_cld3_kiwi_v2`（自移植） | `qca_cld3_peach_v2`（复用小米 18 的 provider + 补丁） | **`qca_cld3_peach_v2` 原厂、无 passthru** | 与 MiAirDrop **同家族**，但它那份 provider 要重编 |
| provider 来源 | MiCode `kiwi_v2` + 自写 passthru 扩展 | 小米 18 已有 + `wlan.patch`(382 KB) | 只能走"打补丁自编" | 最重的工作项 |
| 固件 | 三星 S24U `EZIF amss20.bin` | 三星 **S26U** `peach/amss20.bin` + 小米 18 PM `regdb_xiaomi.bin` | 原厂 `peach/amss20.bin`（无 passthru） | 需换候选固件，`firmware_class.path` 覆盖 |
| AWDL 引擎 | 自研 Rust `owly-awdl` | OWL(C) 移植 `xos_engine` | 二选一（推荐 OWL 移植，见 §4） | 需 NDK 重建 |
| 桥接 | Java `app_process` + `XosBridge` | C++ `libbinder_ndk` + `xos.rc`（`seclabel u:r:ksu:s0`） | 两者都能跑；KSU 有 `ksud sepolicy`/`initrc` | 低风险 |
| 固件回退 | `radio.sh` snapshot/restore + 哈希 | preinit `pending` 标记 + 原厂 ko 回退 | **无 preinit** | 回退逻辑要重写 |
| LSPosed | 自研（经典 XC API） | 自研（`libxposed.api` + DexKit） | LSPosed **v2.2.1** | 需确认是否支持 libxposed API |
| STA 共存 | 会话期独占 | 5 GHz 共存（固件 MCC + hook 快照） | 同信道 149 → 优先做共存 | 体验更好 |

---

## 3. 逐层可行性判定

```
┌─ 第 5 层 MIShare 前端 ─────────── ✅ 现成（5.5.0 含 XOS 客户端 + AirDrop UI 资源）
├─ 第 4 层 AIDL 桥接 ────────────── ✅ 可做（Java 或 C++，ksu 域 + sepolicy patch）
├─ 第 3 层 AWDL 引擎 ────────────── ⚠️ 可移植（OWL 移植 + NDK 重建；需 wonder0/wondertap0）
├─ 第 2 层 Wonder consumer ──────── ⚠️ 需移植到 6.6（mac80211 API 差异）
├─ 第 2 层 PASSTHRU provider ────── ❌ 必须自编（工作量大头）
└─ 第 1 层 固件 ─────────────────── ❌ 需候选固件（不可刷分区，走路径覆盖）
```

### 3.1 为什么**不**走 houji 的路线
houji 是"小米 14 + `kiwi_v2`"，它的驱动补丁、固件（S24U EZIF）、符号 CRC 审计全部针对 `kiwi_v2` 与 6.1 KMI。haotian 是 `peach_v2` + 6.6 KMI，**两者不通用**，照抄等于把 houji 的移植工作在新芯片上重做一遍。

### 3.2 为什么**不**复用小米 `libxos.so`
本机 `find / -name 'libxos*'` **无结果**——15 Pro 根本没带这套闭源库（17/18 系才带）。这也解释了为什么 MiAirDrop 必须自己实现 AIDL 服务。

### 3.3 为什么选 MiAirDrop 架构
- 同 `peach_v2` 驱动家族、同 `peach/` 固件布局 → 芯片层知识可直接复用
- 它已经把"服务怎么被 MIShare 绑定"（AIDL + init + sepolicy）验证过一遍
- 它的 OWL 移植清单（`UPSTREAM.md` 的 7 处改动）就是本机必然会踩的同一批坑
- **唯一要新增的重活**：provider 与 consumer 的内核版本适配

---

## 4. 推荐实施路线（WBS）

### W0 事实基线（✅ 本次已完成）
产出：本文 + 附录 A 探测脚本。**不要**在未做回退设计前对系统做任何写入。

### W1 桩服务验证「接缝」（1–2 天，最低风险，先做）
目标：不改驱动、不碰固件，只证明 **MIShare 会绑定我们注册的 `IDomesticXOsComm/default`**，且界面出现"与 Apple 设备共享"。

做法（参考 houji `XosBridge.java` 的最小集）：
1. 写一个只打日志的 `XosBridge extends Binder`：`addService("com.domestic.xoscomm.IDomesticXOsComm/default", bridge)`，`onTransact` 里 `code==1`（start）打印 `channel`/`caller uid` 后返回成功，`code==2` 打印 stop，`code==3` 返回一段 JSON。
2. 以 `app_process` 启动（`u:r:ksu:s0`），加 `ksud sepolicy patch 'allow platform_app default_android_service service_manager { find }'`，并复刻 houji 的 **`avc_cache` 负缓存驱逐**（`runcon u:r:ksu:s0:c0..7 /system/bin/service list`）。
3. 观察三件事：
   - `logcat` 里 `XOS not available on this device` 是否消失、是否出现 `startDomestXOsComm` 调用（**这是接缝成立的硬证据**）
   - 互传设置页是否出现 Apple 设备相关条目（`pref_key_airdrop_apple_device_send`）
   - `code==1` 收到的 `channel` 是 149 还是别的（决定引擎固定信道）
4. 验收：能稳定收到 start/stop 调用并正确回应，且 MIShare 不崩。

> 这一步能在**不承担任何驱动风险**的前提下回答"到底值不值得继续"，建议先做完再决定是否投入 W2。

### W2 驱动 provider（最重，3–6 周）
目标：让 `qca_cld3_peach_v2` 具备 PASSTHRU/Wonder provider 能力。

1. **取源**：CodeLinaro `qca-wifi-host-cmn` + `qcacld-3.0`（对应 `5.2.1.119O` 的 release tag）；若 MiCode 发布了 `haotian`/`sun` 的 `vendor_qcom_opensource_wlan` 分支，优先用它（与 OEM 二进制差异最小）。
2. **打补丁**：以 MiAirDrop `kernel/patches/wlan.patch`（382 KB）为蓝本，逐块移植。按它自己文档暴露的功能面，需要落地的能力：
   - `pt_*` 模块参数与 HDD passthru control/runtime 层
   - `wondertap` provider（`wondertap_ops` 11 个回调、`get_capabilities`、`channel_schedule_request`、`get_mac_tsf`、`set_station_info`）
   - DP 层：`pt_rate_observer`、`pt_rx_phy`、`pt_tx_observer`（可后置）、MSDU-buffer RX / REO、TX A-MPDU 开关
3. **ABI 保持**：用原厂 `cfg80211.symvers` / `cnss2.symvers` / `ipam.symvers` 固定导出符号（MiAirDrop 的 `kernel/tree/miairdrop-stock-abi/` 就是干这个），避免与系统其它模块不匹配。
4. 验收：`insmod` 成功 → `wlan0` 起来 → `dmesg` 出现 passthru init 成功、**WMI 侧固件接受 passthru 命令**（这一步会同时判定固件是否支持）。

**风险**：`5.2.1.119O` 与 MiAirDrop 目标版本 `5.2.1.91G` 有功能漂移，补丁冲突可能很多。先做"只打 passthru + wondertap provider"的最小集，性能补丁（A-MPDU/REO/observer）后置。

### W3 Wonder consumer 移植到 6.6（1–2 周）
以 `kernel/wonder/main.c` 为骨架，处理 6.12→6.6 的 API 差异（它的注释已经点名要改的地方）：
- `mac80211` 的 `sta_rc_update` 签名、`config(hw, changed)`、`platform_driver.remove` 返回值、`register_net_sysctl` 的 `ctl_table` 形式
- 保持 `BUILD_BUG_ON`（`ops` 偏移 8、`sizeof(wondertap_ops)==11*ptr`、capability 12、init_params 56）——**这是与 provider 的契约，改不得**
- `wonder_enable` 的"忽略 system_server 关闭"逻辑原样保留（MIShare 会写这个 sysctl）
- 本机 `mac80211.ko` / `cfg80211.ko` 在 `/vendor_dlkm`（可替换），若符号不够可一并自定义

### W4 AWDL 引擎（1–2 周）
推荐 **OWL 移植（MiAirDrop `xos_engine/`）**，理由：它已在 `peach_v2` 上跑通过，`UPSTREAM.md` 的 7 处改动就是本机同款驱动会遇到的坑（FCS 未标记、A-MSDU 尾字节、HTC 4 字节、radiotap 字段缺失、双流 HT/VHT caps + 3839 A-MSDU / 3895 MPDU、QoS TID0）。若想改用 Rust `owly-awdl`，等于把 houji 在 `kiwi_v2` 上的行为再在 `peach_v2` 上重验一遍。

要点：
- NDK 交叉编译；依赖 `wonder0`（monitor）+ `wondertap0`（raw）
- nl80211 vendor 命令 `0x001a11`（`SetFrequency/SetFilter/SetFixedTxRate/GetCapabilities/SetChannelSchedule/GetMacTsf/GetChannelStatus/SetStationInfo`）——见 `xos_bridge/include/wonder_wire.h`
- mDNS↔AWDL 桥接、`SO_BINDTOIFINDEX` 绑 `xos0`

### W5 AIDL 桥接 + 归属（3–5 天）
- 二选一：C++ `libbinder_ndk`（MiAirDrop 版，`seclabel u:r:ksu:s0` 由 init 托管）或 Java `app_process`（houji 版，自带 supervisor 与空闲宽限）
- **本机无 module preinit**，但 `ksud` 有 `sepolicy` / `initrc` / `services`：可以（a）用 `ksud initrc refresh` 的 rc 注入机制，或（b）在 `service.sh` 里用 `setsid` 起一个自守护进程。init 托管的好处是"死了自动重启"，自守护也行
- SELinux：`allow platform_app default_android_service service_manager { find }` + 版本化域 `platform_app_36`（targetSdk 36）+ `avc_cache` 驱逐

### W6 LSPosed 模块（2–4 天）
- 共存：hook `WifiInfo` 派生的 STA 快照，5 GHz 时把频率伪装成 2412（MiAirDrop `CoexModule` 思路）。**本机 STA 就在 149**，如果引擎与 STA 同信道，可能**不需要**这一步就能共存，先测再决定
- 接收：跟随"所有人可见（10 分钟）"开关，而不是"必须停在接收页"
- **兼容性待确认**：本机 LSPosed 是 `v2.2.1 (7912)`，MiAirDrop 用的是 `io.github.libxposed.api`（新 API）+ DexKit；若不支持，退回 houji 的经典 `XC_LoadPackage` 写法（更稳，且它已验证能免疫 R8 改名）

### W7 固件候选（与 W2 并行）
- 候选优先级：① 小米 18 系列 `peach/amss20.bin`（若能取到，与 OEM 二进制最贴近）② 三星 S26U `peach/amss20.bin`（MiAirDrop 已验证可用，sha256 `71fc5c2e…`）
- `regdb` 用本机 `regdb_xiaomi.bin` 或 MiAirDrop 的（`f3806be1…`）
- **绝不刷 `/vendor/firmware_mnt`（只读 vfat，且刷错可能无 Wi-Fi 甚至更糟）**：只在模块目录放候选固件，`echo <dir> > /sys/module/firmware_class/parameters/path`，`rmmod`/`insmod` 时生效，退出时恢复
- 判定成功：`dmesg` 中 passthru/WMI 初始化通过 + `iw` 能起 monitor

### W8 模块打包与回退（3–5 天）
- 保持 MiAirDrop 的"失败即回原厂"哲学，但**按本机条件改写**：
  1. 无 preinit → 用 `post-fs-data`/`services` 或控制脚本自己写 `pending` 标记；语义仍是"崩了才会留下标记 → 下次用原厂固件"
  2. `insmod` 失败 → 立即 `insmod` 原厂 `qca_cld3_peach_v2.ko`（原厂文件在 `/vendor_dlkm/lib/modules/`，只读，不需要备份）
  3. 内核版本门（`uname -r` 前缀 `6.6.118-android15-8`）不匹配 → 自我 disable
  4. OTA 后符号 CRC 变化 → `insmod` 会直接被拒（GKI `modversions`），天然安全
- 状态写 `$MODDIR/state/status`，KernelSU 的 action 按钮显示

---

## 5. 关键未知与验证实验

| # | 未知 | 判定方法 | 若失败 |
|---|---|---|---|
| ~~U1~~ | ~~MIShare 是否真的会绑定我们的服务~~ | ✅ **已解决**：会绑定，并调用 `startDomestXOsComm(token, 149)`（见 §0.5） | — |
| ~~U2~~ | ~~是否存在设备白名单/属性门~~ | ✅ **已解决**：门是 `wonder_enable` 文件（C1），不是白名单；已反编译 `com.miui.mishare.connectivity.c` 确认 | — |
| **U8**（新） | 谁能注册 `xos0` 的 NetworkAgent | 用 uid 0 的守护进程调用 `ConnectivityManager.registerNetworkAgent`，看是否绕过 `NETWORK_FACTORY` | 退化为 LSPosed hook 掉 `AwdlServiceClient.registerNetworkAgent` |
| **U9**（新） | 3000 ms 内起 `xos0` 是否现实 | 桩内同步建接口实测 ~65 ms；真实 owly 需预热，测 `radio.sh enter` 的端到端延迟 | 改为"预创建常驻 xos0 + 会话期只 up" |
| U3 | 现有固件是否支持 passthru | W2 驱动起来后看 WMI 是否接受 passthru 命令（`dmesg`） | 换候选固件（W7） |
| U4 | MiCode 是否发布本机 WLAN 源 | 查 `MiCode/vendor_qcom_opensource_wlan` 分支有无 `haotian`/`sun`；无则用 CodeLinaro 对应 tag | 补丁冲突变多，工期上升 |
| ~~U5~~ | ~~LSPosed 2.2.1 是否支持 libxposed API~~ | ✅ **已解决**：经典 XC API 可用，模块已跑通 | — |
| U6 | 6.6 与 6.12 的 wonder 移植量 | 先只编 `wonder.ko`（不接硬件），看编译错误清单 | 参考 AOSP `android15-6.6` 分支是否有 wonder 源 |
| U7 | 同信道共存是否天然可行 | W2 之后同时开 STA（149）+ AWDL（149），看是否掉 Wi-Fi | 改用独占模式 + 退出重连 |

---

## 6. 风险与回退

| 风险 | 概率 | 影响 | 缓解 |
|---|---|---|---|
| 自编 provider `insmod` 失败/崩内核 | 中 | 高（可能 bootloop） | `modversions` 符号不匹配会让 `insmod` 在 init 前被拒；模块默认 `skip_mount`；失败自动 disable；保留原厂 ko 立即回滚 |
| 候选固件与硬件不匹配 | 中 | 中（无 Wi-Fi，可恢复） | 只走 `firmware_class.path`，**不动分区**；退出恢复；模块自带 `pending` 标记回退 |
| OTA 后全盘失效 | 高 | 中 | 内核版本门 + CRC 审计脚本 + 自动 disable |
| HyperOS 4 蓝牙/Wi-Fi 共存压制 BLE 唤醒 | 中 | 中（发现慢） | houji 的教训：先怀疑**组播社交信道错位**（Mac 在 40/160MHz 时社交信道落 44/6），用 L2 单播 + `QU=1` 兜底 |
| 固件/驱动来自其它 OEM 的合规问题 | — | — | 仅在本地使用、不随模块分发；注意 GPL/闭源边界 |
| 变砖 | 低 | 极高 | **不写 boot / 不写 modem / 不写 super**；只做"运行期 insmod + 路径覆盖" |

---

## 7. 里程碑与工期（单人）

| 里程碑 | 内容 | 工期（累计） |
|---|---|---|
| M0 | 事实基线 + 研读 | 0.5 天 ✅ |
| M1 | 桩服务被 MiShare 绑定并调用 `start(149)` | **已完成 ✅**（见 §0.5） |
| M1.5 | 解决 C3：`xos0` 的 NetworkAgent 由高权限守护注册 | +2~3 天 |
| M2 | provider 编译通过 + `insmod` + `wonder0/wondertap0` 出现（同时提供 C1 的 sysctl） | +3~6 周 |
| M3 | `xos0` 起来，与 Mac `awdl0` 单播 IPv6 互通（满足 C2 的 3 s 门） | +3 天 |
| M4 | mDNS 双向发现（含单播 `QU` 兜底） | +3~5 天 |
| M5 | `/Discover` → `/Ask` → `/Upload` 小文件闭环 | +1 周 |
| M6 | LSPosed 共存 / 接收开关 | +3 天 |
| M7 | 性能与稳定性（A-MPDU/A-MSDU/REO + 遥测） | +2~3 周 |

> 止损点已过：M1 证明了接缝可用，剩下的风险集中在 M2（驱动/固件）与 M1.5（NetworkAgent 权限）。

---

## 8. 本机工具链缺口（会影响"在这台电脑上直接开工"）

| 需要 | 现状 | 说明 |
|---|---|---|
| `java` / `javac` | ✅ 有（Oracle JDK） | 可编译 W1 的桩服务，但**转 dex 需要 `d8`** |
| `d8` / `baksmali` / `aapt2` | ❌ 无 | 需装 Android cmdline-tools + build-tools |
| Android NDK | ❌ 无 | W2/W4 必需 |
| `cargo` / `rustc` | ❌ 无 | 只在选 Rust 引擎时需要 |
| `clang` / `cmake` | ❌ / ❌ | 内核模块与 NDK 构建必需 |
| `ninja` | ✅ 有 | — |
| Linux x86_64 构建机 | ❌（Windows） | **内核模块（W2/W3）必须在 Linux 上编**：需要 AOSP `kernel/superproject` + Bazel/DDK + Clang，Windows 不可行 |
| 网络 | ✅ 通 | 可下载 SDK/NDK/源码 |

→ **建议分工**：Windows 这边做 M1（桩服务，只需 d8）、协议/脚本/文档、联调与验证；W2/W3 放到 Linux 机器（或 WSL2 + 独立内核构建目录，注意 Bazel 与磁盘需求几十 GB）。

---

## 9. 现在就能做的 3 件事（按顺序）

1. **装 `d8`**（Android build-tools），把 W1 的桩服务跑起来，看 `logcat` 有没有 `startDomestXOsComm`。这一步不碰驱动、不碰固件，最坏情况就是服务起不来、手机毫无变化。
2. **查 MiCode 是否发布本机 WLAN 源**（U4）——这一条直接决定 W2 是 3 周还是 6 周。
3. **确认 LSPosed 2.2.1 的 API**（U5）——决定 LSPosed 模块用哪套写法；顺带确认 `platform_app_36` 域（targetSdk 36）的 sepolicy 规则要写 `platform_app_36` 还是 `platform_app`。

---

## 附录 A：本次探测脚本

已留在工作区，可直接复跑（只读，无系统改动）：

| 文件 | 用途 |
|---|---|
| `probe-haotian.sh` | 机型/内核/驱动/固件/APK/服务/接口 总览 |
| `probe-haotian-2.sh` | 驱动参数、设备树、固件树、KSU/LSPosed、APK 内 XOS 字符串 |
| `probe-haotian-3.sh` | 固件目录、INI 关键项、`modinfo`、`kallsyms`、dex 内 `IDomesticXOsComm` |
| `probe-haotian-4.sh` | 固件定位（`firmware_mnt`）、芯片身份、`ksud --help`、LSPosed 版本 |
| `probe-haotian-5.sh` | 驱动 passthru/wonder 字符串计数、固件哈希与版本串 |
| `probe-haotian-6.sh` | MiShare 清单组件（AirDrop 相关 Activity/Service） |
| `probe-haotian-7.sh` | 固件 passthru 标记、`iw reg`、驱动参数 |
| `scan_dex.py` / `scan_dex2.py` | 本地解包 APK 扫 dex 字符串（类名、日志、系统属性候选） |

运行方式：

```powershell
adb push .\probe-haotian-N.sh /data/local/tmp/probeN.sh
adb shell 'su -c "sh /data/local/tmp/probeN.sh"'
```

## 附录 B：与参考项目的最小对应关系

| 本机需要 | 从哪抄 | 必须改什么 |
|---|---|---|
| `xos_bridge`（AIDL 服务） | MiAirDrop `xos_bridge/`（C++）或 houji `XosBridge.java` | 服务名/实例名一致即可；启动方式（无 preinit） |
| `xos.rc` / 归属 | MiAirDrop `module/xos.rc`（`seclabel u:r:ksu:s0`） | 用 `ksud` 的机制替代 `injectrc` |
| sepolicy | houji `bridge-supervisor.sh` 的 patch + `avc_cache` 驱逐 | 加 `platform_app_36` |
| WLAN provider | MiAirDrop `kernel/patches/wlan.patch` | 移植到 `5.2.1.119O` + 6.6 KMI |
| Wonder consumer | MiAirDrop `kernel/wonder/main.c` | 6.12 → 6.6 API |
| AWDL 引擎 | MiAirDrop `xos_engine/`（OWL + 7 处改动） | NDK 重建；信道/固件参数 |
| 固件回退 | MiAirDrop `module/controller.sh` + `fw_select.c` 的**设计** | preinit → 自有标记逻辑 |
| 独占/恢复 | houji `radio.sh` 的 `snapshot()/restore()` | 适配本机 Wi-Fi 服务名（`vendor.wifi_hal_legacy`、`wpa_supplicant`） |
| 发现兜底 | houji 的 L2 单播 + `QU=1` mDNS | 直接可用 |
| 遥测与验收口径 | houji `docs/OWLY-XOS-TODO.md` 的测量纪律 | 直接可用 |

---

## 附录 C：本文的证据边界

- 所有「已验证」项来自本机 `adb shell su -c` 的只读命令；未做任何写入（未 `insmod`、未改 sysctl、未改文件）。
- 「固件不含 passthru」是**字符串证据**：`wire506/passthru/wonder` 计数为 0。固件的 passthru 能力可能是编译期特性而不留字符串，**最终判定必须靠 W2 里 WMI 命令是否被接受**。
- MiCode 是否发布 `haotian`/`sun` 的 WLAN 源，本次未确认（GitHub API 被限流、jsDelivr 对该仓库返回 500）。
- MiShare 的类名已混淆（`com.xiaomi.sharop.service.a/b/c`），本文对"门控逻辑"的判断来自字符串与日志文案，未经反编译验证（U2）。
