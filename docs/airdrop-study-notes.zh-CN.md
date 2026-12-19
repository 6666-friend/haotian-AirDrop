# 两个 Android「AirDrop 互通」工程研读笔记

- [ha0xin/houji-airdrop](https://github.com/ha0xin/houji-airdrop) — 小米 14（`houji`），四条路线探索，当前主线 `runtime/owly-xos`
- [wxxsfxyzm/MiAirDrop](https://github.com/wxxsfxyzm/MiAirDrop) — 小米 17 Pro Max（`popsicle`）/ Redmi `myron`，复用小米 18 系列已有能力补齐驱动侧

> 研读方式：两仓库的 README / HANDOVER / TODO / 专题报告 / 关键源码（`XosBridge.java`、`binder_service.cpp`、`wonder_wire.h`、`main.c`、`controller.sh`、`fw_select.c`、`CoexModule.java`、`UPSTREAM.md`、`implementation.md`）逐篇读过；文件清单用 jsDelivr 的 `data.jsdelivr.com` 接口枚举（GitHub HTML 与 API 在本环境被截断/限流）。**未**逐行读的大文件见文末「已读边界」。

---

## 0. 一句话定位

| | houji-airdrop | MiAirDrop |
|---|---|---|
| 本质 | **重写整条链路**：自研 Rust AWDL 引擎 + 移植高通 WLAN 驱动 + 换固件，替掉小米闭源 `libxos.so` | **补齐缺失的一层**：小米 18 系列本就有这套能力，17 系列只缺驱动侧，于是补 `wonder.ko` + AIDL 服务 + OWL 移植 |
| 前端 | 系统原版小米互传（不改、不重签 APK） | 同左（`com.miui.mishare.connectivity`） |
| 代码量 | 大（驱动 + 固件适配 + Rust 引擎 + 桥接 + App + 36 篇报告） | 小（约百来个文件，`xos_engine` 为 OWL 移植） |
| 工程风格 | 长周期性能工程：遥测驱动、口径校准、逐项归因 | 短周期产品化：幂等脚本、失败自动回退、"绝不变砖" |
| 两者共同赌注 | 都押在 **AIDL `IDomesticXOsComm` 这一个接缝** + **Wonder/PASSTHRU 驱动 + 特殊 WLAN 固件 + L2 TAP `xos0`** 上 | 同 |

这两份工作是同一问题的两个解：**AirDrop 不是"传文件"，而是"用 Apple 的无线调度（AWDL）把文件传出去"**。Android 没有 AWDL 接口，所以必须自造一条 L2 链路，再让系统原版互传在这条链路上跑它原本的 mDNS + TLS + HTTP 流程。

---

## 1. 共同的技术底座（先建立这张地图）

```
小米原版互传 MIShare.apk / com.miui.mishare.connectivity
    │  ① AIDL Binder：com.domestic.xoscomm.IDomesticXOsComm/default
    │     startDomestXOsComm(token, channel) / stopDomestXOsComm() / status()
    ▼
桥接层（Java app_process 或 C++ libbinder_ndk）
    │  ② 拉起/停止无线会话，管理客户端死亡与空闲回收
    ▼
用户态 AWDL 引擎（Rust owly-awdl 或 OWL/C 移植）
    │  ③ PSF/MIF 时钟同步、主节点选举、信道序列、A-MSDU、BlockAck、mDNS↔AWDL TLV
    ▼
L2 TAP 接口 xos0（不是 TUN）  ←→  硬件队列 wonder0 / wondertap0
    │  ④ 用户态 NDP(邻居发现)、RFC2464 组播 MAC 修正、mDNS 单播→组播转投
    ▼
Wonder / PASSTHRU 驱动（树外 .ko）+ 特殊 WLAN 固件（ezif / peach amss20.bin）
    ▼
WCN7850 射频 ←→ iPhone / Mac 原生 awdl0
```

四层里，**②③④ 是软件工程，⑤（驱动+固件）是能力上限**。两个仓库最值得学的差异恰恰在这里：houji 自己去改驱动/换固件把上限从 HT20 MCS3 拉到 VHT80 2SS MCS9；MiAirDrop 承认自己改不动驱动，于是**只补 consumer 层，把 provider 让给小米**。

上层 AirDrop 协议（两家都必须命中，否则 Apple 不认）：

- mDNS 服务 `_airdrop._tcp`，TXT flags `0x089`（owly 的选择；不宣告 DVZip → Apple 侧走 gzip）
- TLS 1.3 + 自签证书（信任对端自签）
- `POST /Discover`（拿对端名字/型号/媒体能力）→ `POST /Ask`（bplist：`SenderID`、`SenderComputerName`、`BundleID=com.apple.finder`、`TransferID`、`Files/Items`）→ `POST /Upload`（`Transfer-Encoding: chunked`，`application/x-dvzip` = CPIO odc + gzip 流式打包）
- 单文件 > 8 GiB−1 要自动切 `application/zip`（CPIO 的 33-bit 八进制大小上限）——这条在 houji 的 Mosey 逆向报告里有明确记载

---

## 2. houji-airdrop 深读

### 2.1 四条路线，以及为什么最后选了第四条

| # | 路线 | 关键结论 |
|---|---|---|
| 1 | Google Quick Share / Mosey（三星提取） | 能跑通，但依赖移植的三星系统组件，不属于"原版体验" |
| 2 | 小米 XOS `libxos.so` + 原版互传 | 从符号/依赖判断 `libxos.so` 是 **OWL 的衍生实现**；实测空口仅 **HT20 1SS MCS3**、无远端 Peer 关联、无硬件 TX A-MPDU、独占无线电 |
| 3 | 基于 `t4t5/owly` 的独立 App | 协议最自由（L3 TUN `owly0`），但只能 App 内选文件，没有分享菜单/超级岛/相册入库/后台常驻 → **已暂缓** |
| 4 | **原版互传 + owly 高速后端（主线）** | 自研 AIDL `XosBridge` + Rust `owly-awdl`（L2 TAP `xos0`）+ 适配驱动，完全替代 `libxos.so` |

这条演进线的判断很关键：**用户体验的护城河在系统前端（分享菜单、BLE 唤醒、超级岛、相册入库），不在协议栈**。所以最终把"协议栈"换成自己能改的，把"前端"完整保留。

### 2.2 主线的三个"非显然"设计

**(a) 为什么必须 `pt_remote_multi=1`，而不能预绑定对端 MAC**

原版 `MIShare` 的 `AwdlServiceClient` 只在会话开始时调**一次** `startDomestXOsComm(149)`，**不传对端 MAC**，也不会为每台发现的设备重建会话。它在**一个持久的 `xos0` 上同时做 `ff02::fb` 组播发现和对任意 Apple 设备的 TLS 收发**。

所以驱动必须支持：`pt_remote_peer_ctl`（`0600`，`add <mac>` / `del <mac>` / `clear`）动态创建/关联/释放最多 **8** 个 peer 槽位，由用户态 `KernelPeerSync` 异步写 sysfs。预绑定单一 MAC 的方案（独立 App 路线用 `pt_remote_assoc=1` 重载驱动）在这里根本走不通。

**(b) 为什么换 `ezif.bin` 才解锁硬件聚合**

- `dzf2.bin`：只能软件 A-MSDU，16 MiB TCP 约 6.85 MB/s
- `ezif-amss20.bin`（`wire506=1`）+ `pt_tx_ampdu=1` + `HOUJI_OWLY_TX_ADDBA=2`：硬件 TX A-MPDU → **64.08 MB/s**
- 配 `pt_rx_msdu_buf=1` + `pt_rx_ezif_marked=1` + `pt_remote_reo=2` + TID0 REO 窗口 **256**：接收侧走 MSDU-buffer RX

即"固件里有没有 passthru+聚合通路"直接决定了 10 倍量级的差距，用户态只是把能力用起来。

**(c) SELinux 不降级也能连上（最漂亮的 hacks 之一）**

`MIShare` 是 `platform_app`（Android 17 上是版本化域 `platform_app_36`），要 `find` 到 `default_android_service`。做法：
1. `ksud sepolicy patch 'allow platform_app default_android_service service_manager { find }'`（并放行 `platform_app_35..37`）
2. `servicemanager` 有 512 节点的 **`avc_cache` 负缓存**，首次被拒后会一直拒。于是每次启动先跑
   `runcon u:r:ksu:s0:c{0..7} /system/bin/service list` 去**驱逐负缓存**，再让系统服务绑定成功。

全程保持 `Enforcing`。这条经验对任何"要给系统特权应用塞一个自建 Binder 服务"的场景都通用。

### 2.3 Android IPv6 / mDNS 的三个坑（都必须在 TAP 边上打补丁）

1. **组播以太网目的 MAC**：Linux `ip6_rcv_core` 会丢弃目的 MAC 为 `ff:ff:ff:ff:ff:ff` 的 IPv6 包。`owly-awdl` 序列化时统一按 **RFC 2464** 映射成 `33:33:..`。
2. **system_server 抢 mDNS 单播**：`MIShare` 用系统 `NsdManager` 注册，`NsdService` 在 `xos0` 上用 `SO_BINDTODEVICE` 绑了 `:5353`，会抢走发给本机 link-local 的单播 mDNS 响应。`houji-runner` 在投递前把合法的单播 `QR=1` 响应**改写投递到 `ff02::fb` 并重算 UDPv6 校验和**，让 `RawMdnsBrowser` 的 `MulticastSocket` 稳定收到。
3. **邻居发现没人做**：AWDL 不承载 NDP，所以在用户态实现 `ndp.rs`（NS/NA 应答），再配 `ip -6 route`/策略路由表 `10074`。

### 2.4 性能工程：这部分是整份仓库最值得抄的方法论

**分层口径**（避免自欺）：
- 空口 PHY 上限：VHT80 2SS MCS9 SGI = **866.7 Mbps**（1SS 则 433.3）
- 阶段性工程目标：单向 TCP **500–650 Mbps**
- 实测（校准后，`connect()` 后计时）：小米→Mac 64 MiB ≈ 347 Mbps；Mac→小米 64 MiB ≈ 303 Mbps

**遥测三件套**（必须同步采）：
- `pt_rate_observe`（`dp_pt_rate_observer.h`）：本端 TX 实际 MCS/NSS/BW、MPDU/PPDU 聚合深度、硬件重传、`NO_ACK`
- `pt_rx_phy_peer` / `pt_rx_phy_stats`（`dp_rx.c` / `dp_pt_rx_phy.h`）：对端入向真实 RX PHY
- `OWLY_RX_GAPS`（`matched / missing / host_delayed`）+ `pt_rx_msdu_stats` + `tap_rx_invalid`

**最有价值的单点归因**（报告 35 → 36）：
`1 GiB` 接收出现硬件 `NO_ACK` 高达 **38.22%–43.11%**，根因是**物理窗错配 + 调度叠加**（纯 TCP ACK 被 A-MSDU 凑包逻辑等待、per-peer 配额被单流锁死、`unicast_wait()` 在连续同信道时槽仍扣 3 TU 保护间隔）。修完（A1–A5+A7）：
- `1 GiB` RX：`188.01 s` → **`43.569 s`**（5.71 → **24.64 MB/s**，峰值 50.53 MB/s）
- `NO_ACK`：38%–43% → **1.46%**，`tries/completed` 1.24–1.92 → **1.028**，全链路 0 丢包

**自我纠偏的证据**（这才是"工程"和"玄学"的分界）：
- 明确驳回"仅 10% 有效空口"的推断（866.7 × 10% ≈ 86.7 Mbps，与实测 300–375 Mbps 不符）
- 明确驳回违反 RFC 8200 最小 IPv6 链路 MTU（1280）的参数
- 明确说明"`air_rx_kernel_drops=0` 只证明该 packet socket 环没溢出，不代表驱动/固件/空口零丢包"
- 明确说明"不能凭 22%–31% 半秒平均 CPU 推定无瞬时抢占或 softirq 瓶颈"
- 一次内存载荷短测得 `180/402/595/394 Mbps`，但脚本警告 `自动断开 AP 未生效`、未采 PHY 观测 → **主动标注"不可作为无 AP 基线"**

### 2.5 一个被证伪的假设（教学价值最高的一段）

HyperOS 4 上"Mac 未开访达时从小米发起分享要 17–51 s 才唤醒，且约 12 s 后掉线"。初判：三星 `ezif.bin` 与新版 BT 固件在 WCN7850 上共存压制了 BLE 广播。

后来做了三组对照（Mac 侧盯 `8770` 端口）+ `awdl0` 抓包，结论反转：

- 重启后连续 6 轮：BLE **0.25–1.4 s** 稳定唤醒，`20–40 s` 保持 OPEN → **不是 `ezif.bin` 压制**
- 抓包实锤：Mac 连在**信道 40（160 MHz）**时，其 AWDL **组播社交信道落在 44 / 6**，而手机固定在 **149**，所以双向单播（ICMPv6）100% 通、**双向组播 `ff02::fb` 全丢**
- 缓解方案：`peer_up` 时用 **L2 单播 MAC + IPv6 `ff02::fb` + `QU=1`** 发 mDNS 查询（并拦截 `MIShare` 的组播查询自动单播克隆），走 149 单播通道，由 `maybe_fanout_mdns_slice` 收回单播应答 → 34 s `0` 发现 → 完整 `Peer found → /Discover 200 OK → DEVICE_FOUND`

**教训**：在多信道/多宿主环境里，"组播收不到"要先怀疑**社交信道错位**，而不是先怀疑驱动/蓝牙共存。

### 2.6 已知边界（作者自己写得很清楚）

- 固定信道 149，会话期 `pt_exclusive=1` **独占无线电**，普通 Wi-Fi STA 会断（退出后 3–5 s 重连）
- 只有"所有人"可见，**没有"仅限联系人"**（身份证书校验未做）
- Live Photo `.pvt` 只做到"与原版 `MIShare` 同水平"的部分兼容
- `#8` 会话级切信道 44（5220 MHz VHT80）法律上可行，但全栈硬阻塞：`hdd_pt_vht80()` 硬编码只放行 `5745..=5805`；`pt_zero_serial=1` 限制单次加载最多 4 次调频；`pt_sta_coexist=1` 禁止运行期切频；用户态多处硬编码 149
- `#9` BA 所有权仍是悬案：真机 `tx_req=4 rx_resp=0`，但"软件看不到 ADDBA Resp"不等于"硬件聚合没成立"
- `#10` 9+ 台 Apple 设备时，用户态发现表与内核 `WMA_PT_MAX_PEERS=8` 会震荡淘汰

---

## 3. MiAirDrop 深读

### 3.1 定位：不是"实现 AirDrop"，是"补齐驱动侧"

小米 18 系列出厂就带：小米互传 App + XOS 服务 + 支持 Wonder passthru 的 WLAN 驱动/固件。17 Pro Max 缺的只是驱动侧。于是本项目提供：
- `kernel/wonder/`：Wonder **consumer**（`wonder.ko`），基于 AOSP `kernel/common` 的 Wonder driver，为 GKI 6.12 改写
- `kernel/patches/`：`wlan.patch`（382 KB）、`xiaomi-kernel.patch`（202 KB）、`dataipa.patch`（26 KB）——即 WLAN **provider** 侧
- `xos_bridge/` + `xos_engine/` + `module/` + `lsposed/`

### 3.2 Wonder 组件模型的三个细节

**(a) 组件绑定 + ABI 硬校验**（`kernel/wonder/main.c`）
- `compatible = "google,wonder-drv-v1"`，作为 component master 绑定 provider 节点
- 必须 `provider->version == WONDER_VERSION_XIAOMI_1_6_5` 且 11 个 ops 齐全（`init/deinit/set_freq/set_filter/set_fixed_tx_rate/set_tx_rate_mask/get_capabilities/channel_schedule_request/get_mac_tsf/get_channel_status_report/set_station_info`）
- `BUILD_BUG_ON` 校验：`ops` 偏移 8、`sizeof(wondertap_ops) == 11*sizeof(void*)`、`capability == 12`、`init_params == 56` → **结构体尺寸不符直接编译期报错**，比运行期猜好太多
- 17 Pro Max 的 DT 有 CNSS provider 节点但**没有 Wonder master 节点**，于是用 `provider_path=/soc/qcom,cnss-vendor-wlan-wonder` 参数兜底，自己 `platform_device_register_data` 造一个 master

**(b) `wonder_enable` 的"骗过云控"技巧**
`sysctl net/wonder/wonder_enable` 的 write handler 里：当 `system_server` 写入 0 时，**忽略但返回成功**，只打一行 `ignored wonder_enable=0 from system_server`。目的：不让小米的云控开关关掉 AirDrop。这是个很实用的"平台开关劫持"范式。

**(c) AIDL 手写（C++，`libbinder_ndk`）**
- `AIBinder_Class_define("com.domestic.xoscomm.IDomesticXOsComm", ...)`
- transact code：`1 = start(token, channel)`、`2 = stop()`、`3 = status()`（返回 JSON 字符串）
- **channel 只允许 6 或 149**，其它返回 `EOPNOTSUPP`
- `AIBinder_linkToDeath` + `generation` + `Cookie` 做客户端死亡清理，避免旧代回调误杀新会话
- `AServiceManager_addService` 通过 `dlsym(RTLD_DEFAULT, ...)` 拿（不硬链 libbinder）
- 注释里写清了为什么不用 lazy service：**servicemanager 只会 lazy 启动 VINTF 声明过的实例，而模块无法声明 VINTF** → 于是用 `injectrc` 注入 `xos.rc`，让 **init 来托管**这个服务

> 对比 houji：那边是 `app_process` 跑一个 `extends Binder` 的 Java 进程（`XosBridge.java`）+ `bridge-supervisor.sh` 守护 + 2 s 去抖；这边是原生 C++ + init rc。前者改起来快、能复用 shell 脚本；后者更"系统"、生命周期更干净。

### 3.3 5 GHz STA 共存：一行 hook 换来体验

`CoexModule.java` 的核心洞察写得非常清楚：

> `WifiConflictManager` 的所有 STA/AWDL 冲突判定（启动 handoff、启动后复查、"5 GHz STA 已连而 AWDL 活跃"、两条发送路径）**都从同一份基于 `WifiInfo` 构建的 STA 快照**推出来。

于是 hook 那个快照工厂，**当 STA 在 5 GHz 时把快照里的频率改写成 2412**：App 认为"没有冲突"，于是**永不断开 Wi-Fi**；真实连接未被触碰。真正让 AWDL 与 STA 并存的是**固件 MCC**（`qca_cld3_peach_v2` 的 `wonder_allow_mcc`）。

配套还有 `ReceiveWindow` / `ReceivePage`：让"接收"跟随小米互传的"所有人可见（10 分钟）"开关，而不是"必须停在接收页"。这就是 README 里那句"没有 LSPosed 模块时是原厂行为"的来源。

> 对比 houji：选择**会话期独占无线电**（简单、干净、吞吐上限高），代价是 Wi-Fi 断 3–5 s。MiAirDrop 选择**共存**（体验好），代价是必须靠固件 MCC + hook 掩盖冲突。

### 3.4 两条关键的"硬件事实"

**(a) `dp_rx_buffer_size=4096` 必须覆盖 INI**
`module/controller.sh` 每次开机都会把 `/vendor/firmware/wlan/qca_cld/peach_v2/WCNSS_qcom_cfg.ini` 复制到模块的 firmware 目录并**追加/替换 `dp_rx_buffer_size=4096`**：
> 2048 字节的 RX 缓冲下，Mac 发来的一个 A-MSDU 会跨多个 buffer，**到达时没有它的开头**。引擎向对端通告 Max MPDU 3895，正好让每个 MPDU 装进一个 buffer。

这是"引擎侧声明的上限必须与驱动侧缓冲区大小对齐"的教科书案例——两边差一点就是"全部丢弃且日志看起来像协议错误"。

**(b) 加载顺序有硬约束**
`insmod provider` 之后 `wlan0` **要等固件 boot 把目标配置（RF 链数）下发完才出现**，而 consumer 的 capability 查询读的正是这份配置。所以脚本先 `wait_for 30 wlan0_exists`，再 `restore_wifi`，最后才 `insmod wonder.ko` → `wait_for sysctl_ready` → `echo 1 > wonder_enable`。

### 3.5 OWL 移植的 7 处改动（`xos_engine/UPSTREAM.md`）——最有复用价值的踩坑清单

| 文件 | 改动 | 原因（原文要点） |
|---|---|---|
| `rx.c` `awdl_rx_action` | 最后一个 TLV 之后的尾随字节**记录而非拒帧** | Wonder 驱动交付的帧带 FCS 但 radiotap 不置位；小米的库也是这么容忍的 |
| `tx.c/h` `awdl_init_service_params_tlv` | Service Parameters TLV 值可由平台提供 | macOS 只接受"本 TLV bloom filter 里声明过的服务"的 Service Response，且要求有新更新指示；OWL 一直发全零 |
| `rx.c/h` `awdl_rx_data_amsdu` | 不足一个子帧头的字节**直接结束 A-MSDU**；最多解 16 个子帧 | Wonder 驱动不置 FCS 标志但留着 FCS → 每个 A-MSDU 都因最后 4 字节失败被整帧丢弃（Mac→手机的传输会卡死） |
| `rx.c` `awdl_rx` | 跳过带 Order 位（+HTC）的 QoS data 帧的 **4 字节 HT Control** | macOS 在大流量上会置这个位；不跳则载荷解析错位被丢 |
| `tx.c/h` `awdl_init_ht_capabilities_tlv` / `vht_capabilities_tlv` | MIF 里带**双流** HT caps + 802.11 container TLV（VHT caps），但 **Max A-MSDU 3839 / Max MPDU 3895** | 对齐 Apple 对端通告；这两个上限保证每个收到的 MPDU 落在单个 4096 字节 WLAN RX 缓冲内 |
| `rx.c` `awdl_rx` | `radiotap_parse()` 前**先初始化 `rssi` 与 `flags`** | Wonder 只给 Channel 字段，不给 Flags/Antenna-signal → 未初始化导致"整帧当 FCS 坏/被多剥 4 字节/因 RSSI 被忽略"三种随机行为 |
| `tx.c/h` `ieee80211_init_awdl_data_hdr` | 数据帧按 **QoS data（TID 0）** 发，`awdl_tx_qos` 可切回 | Apple 与小米 `libxos` 都这么发 |

这和 houji 那边的坑是**同一族**：FCS 标志缺失、A-MSDU 尾部处理、HTC、radiotap 字段缺失、Max MPDU 与 RX 缓冲对齐。**不同驱动、不同语言、不同固件，撞的是同一批墙**——说明这些是 Wonder/PASSTHRU 这条路线的结构性坑，而不是某个实现的 bug。

### 3.6 「绝不变砖」的失败回退设计（这部分最值得抄）

四层保险：

1. **固件层**（`module/preinit/fw_select.c`，KernelSU **module preinit** 阶段跑）
   - 先把 `pending` 标记 `fsync` 落盘（**必须在固件可能被请求之前**）
   - 再把 `/sys/module/firmware_class/parameters/path` 指向模块的固件目录
   - 下次开机若 `pending` 还在 → 说明**上次开机崩了/卡住了**：`rename(pending, skipped)` 并**继续用原厂固件**
   - `controller.sh` 确认成功后删 `pending`；见到 `skipped` → 自我 `ksud module disable`
2. **内核版本层**：`uname -r` 不匹配 `KERNEL_BASE` → 删标记、自我禁用、等重启回原厂
3. **驱动层**：`insmod` 失败（OTA 后符号 CRC 变了会在 init 前被拒）→ **立刻 `insmod` 原厂 ko** + 自我禁用
4. **服务层**：`wait_for` 每一步都有一秒级轮询 + 超时，`die()` 统一 `restore_wifi` + 写 status
   - 细节：`system_server` 不能拿日志文件当 stdout/stderr（会 `FAILED_TRANSACTION`），所以所有 Android shell 命令必须走管道（`android()` 包装）
   - `xos_bridge --wire-selftest` / `--runtime-test` / `--runtime-repeat-test` / `--probe`：可独立验证 AIDL 编解码、native 资源、`xos0/wonder0/wondertap0` 三个接口是否齐活
5. **状态可见**：所有状态写 `$MODDIR/state/status`，KernelSU 的模块"操作"按钮（`action.sh`）直接显示，用户不用翻日志

另外 `kernel/tree/miairdrop-stock-abi/{cfg80211,cnss2,ipam}.symvers` 的存在说明：**为了让 provider 与系统其余模块 ABI 兼容，把原厂 symvers 固定下来了**——比 houji 的"570 符号 CRC 审计脚本"是同一目标的两种做法（动态审计 vs 静态固定）。

---

## 4. 逐维度对照

### 4.1 架构与实现

| 维度 | houji-airdrop | MiAirDrop |
|---|---|---|
| 目标设备 | 小米 14 `houji`（HyperOS 3/4，SDK ≥36） | 小米 17 Pro Max `popsicle` + Redmi `myron`（OS 4.0.8.0） |
| 内核 | GKI `6.1.*-android14-11-*` | GKI **6.12.69**（android16-6.12） |
| WLAN 驱动 | 从 MiCode `kiwi_v2` 移植（`qca_cld3_kiwi_v2`） | 复用小米 18 的 provider：`qca_cld3_peach_v2` + 补 patches |
| 固件 | 三星 SM-S928B 官方 `S928BXXU6EZIF` 的 `amss20.bin` | 三星 **S26 Ultra** `peach/amss20.bin` + 小米 18 Pro Max `regdb_xiaomi.bin` |
| AWDL 引擎 | **Rust 自研** `owly-awdl`（+ 借用 `t4t5/owly` 的协议理解） | **OWL(C) 移植**（`0ee3263f`）+ radiotap + libev |
| 虚拟接口 | L2 TAP `xos0`（`IFF_VNET_HDR` + TSO6，mtu 1450，mtu/路由表 10074） | L2 TAP `xos0`（+ `wonder0` 监听、`wondertap0` 原始） |
| 桥接 | `app_process` + Java `XosBridge extends Binder` + `bridge-supervisor.sh` | C++ `libbinder_ndk` + `injectrc` 注入 `xos.rc` 由 init 托管 |
| 多对端 | `pt_remote_multi=1` + `pt_remote_peer_ctl`（8 槽，动态 add/del/clear） | 由小米 provider 原生提供 |
| 硬件聚合 | `HOUJI_OWLY_TX_ADDBA=2` + `pt_tx_ampdu=1` + `pt_dynamic_rate=1` | 同上（`wonder_allow_mcc` 等参数调优） |
| RX 缓冲 | `pt_rx_msdu_buf=1` + REO 窗口 **256** | INI `dp_rx_buffer_size=4096` + 通告 Max MPDU 3895 |
| 数据面性能 | `TPACKET_V2` 16 KiB×2048 mmap 环、`sendmmsg(32)`、TX 池 128..512、用户态 TSO6 分段 | 未做等量优化（依赖 OWL 原生路径） |
| STA 共存 | **会话期独占**，退出 3–5 s 重连 Wi-Fi | **5 GHz 共存**（固件 MCC + hook 快照伪造 2412） |
| LSPosed | 自研 `Houji AirDrop`：放行 AIDL 可用性检测、抑制独占期 `WIFI_STATE_CHANGED` 误判、修相册分享 URI 授权 | `MiAirDrop Coex`（libxposed API + DexKit）：接收跟随"所有人"开关 + 5 GHz 共存 |
| 一致性/回滚 | `radio.sh` `snapshot()`/`restore()` + 固件/驱动哈希 + `check-ko-crc.sh` 动态 570 符号审计 | preinit `pending` 标记 + 原厂 ko/固件回退 + 自动自我禁用 |
| 抗混淆 | 动态 hook `registerReceiver` 拦截所有 `WIFI_STATE_CHANGED`（免疫 R8 改名） | `StaInfoResolver` 用 DexKit 定位快照工厂 + 运行时按值找唯一的 int 频率字段 |
| 文档 | 极详尽：HANDOVER + 21 KB TODO + 编号报告 34–37 + 匿名化遥测归档 | 克制：README + `UPSTREAM.md`（改动逐条注明 `MiAirDrop:` 注释）+ `blobs/SHA256SUMS` |

### 4.2 结果与性能（注意口径不同，不可直接横比）

| | houji-airdrop | MiAirDrop |
|---|---|---|
| 裸 TCP（`xos0` ↔ Mac `awdl0`） | 16 MiB：小米→Mac **64.08 MB/s**、Mac→小米 9.55 MB/s；64 MiB ≈ 347 / 303 Mbps | 未公开同类数据 |
| 原版互传端到端 | `1 GiB` RX **43.569 s（24.64 MB/s）**、`157.80 MB` 视频 TX 正文 **18.79 MB/s** | README 未给吞吐，只给"可用" |
| 冷启动 | `radio.sh enter` 3.16 s；`startDomestXOsComm` 3.44–3.62 s | `controller.sh` 开机流程，未量化 |
| 发现 | 接收侧 NSD 就绪 1.46 s 收到 `/Discover`；发送侧 2.43 s 出头像 | 未量化（受 LSPosed 开关行为影响） |

houji 的数字是**在大量内核遥测 + 多次校准**之后给的，且明确标注样本量不足的地方"不能据此宣称瓶颈已消除"。这点比数字本身更重要。

---

## 5. 这两个仓库合起来教了什么

### 5.1 选对接缝，胜过重写一切
两家都不约而同地选择**实现 `com.domestic.xoscomm.IDomesticXOsComm/default` 这一个 Binder 接口**，让系统原版 APK 原封不动地跑在上面。收益巨大：分享菜单、BLE 近场唤醒、超级岛弹窗、相册入库、后台常驻**全部免费继承**，且不需要重签名/改 APK（避免破坏系统签名与 `platform_app` 权限）。

代价也明确：必须精确复刻它的**病态假设**——只调一次 `start(149)`、不传 MAC、在单一持久 TAP 上同时做发现与收发。

### 5.2 能力上限在固件，工程上限在数据面
- 固件决定"有没有 passthru + 硬件聚合"（`dzf2` vs `ezif`：6.85 → 64 MB/s）
- 数据面决定"能把多少能力榨出来"（TPACKET 环、`sendmmsg`、TSO6、A-MSDU 阶梯、BA 所有权）

### 5.3 Android 网络栈会主动和你作对
必须处理的清单（两家都踩过）：
- IPv6 组播帧的以太网目的 MAC 必须是 `33:33:..`
- AWDL 不承载 NDP → 用户态邻居发现
- `system_server` 的 `NsdService` 会抢 `:5353` 单播
- TAP 需要 `IFF_VNET_HDR` + `TUNE_OFFLOAD`，否则大段 TCP 全走拷贝
- mDNS 组播依赖**社交信道对齐**，信道一错就是"单播全通、组播全丢"

### 5.4 "失败必须回到可用的原厂状态"
两份仓库在这点上都是产品级：
- houji：`snapshot()` 动态记录当前 OTA 基线 → `restore()` 同次启动校验还原；跨启动（`saved_boot != boot_id`）清空旧哈希防 OTA 后卡死
- MiAirDrop：`pending` 标记的语义设计（**崩了才会留下**）比"启动成功才写标记"更稳，因为它能区分"没跑"和"跑了但挂了"

### 5.5 没有同步遥测，就不要下结论
houji 的 TODO 里反复出现的句式是"本轮关闭了速率/PHY 观测，故不可作为基线"、"样本量 1 轮 vs 2 轮，不能宣称稳定"。反面教材是自己给自己的：先怀疑 `ezif.bin` 压制 BLE（17–51 s），三组对照 + 抓包后推翻，真因是组播社交信道错位。

### 5.6 文档即工程资产
houji 的 `HANDOVER.md`（14 KB）+ `OWLY-XOS-TODO.md`（21 KB）把"已做什么/为什么/边界/下一步/验收标准"写得可以直接交接；MiAirDrop 的 `UPSTREAM.md` 把每一处对上游的改动列成"文件 / 改动 / 原因"三列表，并给每处加 `MiAirDrop:` 注释——这是 fork 别人的代码时最好的习惯。

---

## 6. 若要复刻/移植，我建议的路线

**先判断你缺哪一层：**

| 你的设备情况 | 起点 | 参照 |
|---|---|---|
| 出厂就有"与 Apple 设备共享"（小米 18 系等），但缺驱动/Wonder consumer | 抄 MiAirDrop：写 consumer + 补 patches + AIDL + 回退 | MiAirDrop 全仓库 |
| 有 Wonder/PASSTHRU provider，但无 XOS 服务 | 抄 houji 的 `XosBridge` + `radio.sh`，引擎用 owly | `runtime/owly-xos/` |
| 完全无 provider（老机型） | 只能走 houji 的路线：移植驱动 + 换固件 + 自研引擎 | `driver/` + `native/owly/` |

**无论哪条，落地顺序建议：**

1. **先证明 AIDL 接缝**：空实现，只用 `--wire-selftest` 级别的自测跑通 `start/stop/status` 编解码与死亡回调（不碰硬件）
2. **再证明 `xos0` 能通**：`radio.sh enter` → `xos0` 起来 → 与 Mac `awdl0` 互 ping IPv6 link-local（此时 A-MSDU/聚合全关，只验证链路）
3. **再证明发现**：mDNS 双向（先单播 `QU` 兜底，再修社交信道对齐的组播）
4. **再证明协议**：`/Discover` → `/Ask` → `/Upload` 小文件（1 KB / 1 MB / 100 MB）
5. **最后才做性能**：打开 A-MPDU、A-MSDU、REO 窗口，同时打开 `pt_rate_observe` + `pt_rx_phy_stats` + `RxGaps`，**按"同一口径、交替多轮、记录驻留/重传/TCP 状态"来验收**
6. **回退机制在步骤 1 之前就要写好**（固件标记 / 原厂 ko 恢复 / 自动禁用）

---

## 7. 已读边界（避免过度声称）

- 两仓库的 `docs/airdrop/` 报告我只读了 34–37 的索引与 37 全文；35/36 读了摘要与结论段，未逐段核对数值推导
- `native/owly/docs/SPEC.md`（42 KB，AWDL 协议规范）与 `conformance.md` 未读；`owly-awdl/src/*.rs`（`node.rs`/`driver.rs`/`tlv.rs` 等）只看了文件名与文档中的交叉引用
- MiAirDrop 的 `kernel/patches/wlan.patch`（382 KB）、`xiaomi-kernel.patch`（202 KB）未逐行读；`xos_engine/` 未出现在 jsDelivr 的文件清单里（`UPSTREAM.md` 可正常读取），故其源码结构我只有 `UPSTREAM.md` 这一层的了解
- 所有性能数字都是**仓库作者的自测值**，我未复现
- 本环境的 shell 无法启动（`0xC0000142` DLL 初始化失败），因此没有 clone / grep 本地代码，全部通过 raw 文件读取
