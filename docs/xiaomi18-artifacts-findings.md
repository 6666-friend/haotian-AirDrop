# 小米 18 系（hongkong / madrid）镜像里的真实实现 — 关键发现

> 来源：`hongkong-ota_full-OS4.0.36.0.XFRCNXM-user-17.0` 的 `vendor.img` / `vendor_dlkm.img`（EROFS，WSL 内核 natively 挂载）
> 归档：`G:\airdrop\artifacts\hongkong18\`

---

## 1. 捞出来的东西

| 文件 | 大小 | 是什么 |
|---|---|---|
| `DomesticXOsComm` | 51 KB | **真正的 XOS 服务**（AIDL HAL，`/vendor/bin/hw/`） |
| `com.domestic.xoscomm-V1-ndk.so` | 52 KB | AIDL NDK 实现 |
| `libxos.so` | 117 KB | 小米闭源 AWDL 引擎（**基于 OWL**，见 §4） |
| `domesticxoscomm.rc` | 218 B | init 配置 |
| `manifest_com.domestic.xoscomm.xml` | 282 B | **VINTF 声明** |
| `wonder.ko` | 121 KB | 真实 Wonder consumer（Google 署名） |
| `qca_cld3_wcn7750.ko` | 21.8 MB | 带 Wonder provider 的驱动（CNG/WCN7750） |

---

## 2. 服务形态：lazy AIDL HAL（这解答了 `waitForDeclaredService`）

`domesticxoscomm.rc`：

```
service domesticxoscomm /vendor/bin/hw/DomesticXOsComm
    interface aidl com.domestic.xoscomm.IDomesticXOsComm/default
    user system
    group system inet
    disabled
    oneshot
    capabilities NET_ADMIN NET_RAW
```

`manifest_com.domestic.xoscomm.xml`：

```xml
<hal format="aidl">
    <name>com.domestic.xoscomm</name>
    <fqname>IDomesticXOsComm/default</fqname>
</hal>
```

`DomesticXOsComm` 的符号里有：

```
AServiceManager_registerLazyService
AServiceManager_setActiveServicesCallback
ABinderProcess_startThreadPool / joinThreadPool
dlopen("com.domestic.xoscomm-V1-ndk.so") → domestic_xos_start / domestic_xoscomm_stop / status
```

**含义**：
1. 真实设备上它是 **VINTF 声明的 lazy service**，所以 MiShare 的 `waitForDeclaredService()` 一次就成，
   不会走到 `getService()` 回退，也不需要 SELinux 补丁。
2. 服务进程是 **uid system**（不是 root），靠 `NET_ADMIN`/`NET_RAW` capabilities 操作网络。
3. 我们手动 `addService` 的服务**永远不是 lazy/declared** → 只能走 `getService()` 回退，
   因此必然需要 `allow platform_app* default_android_service service_manager find`（已在 haotian 验证）。

> 这也说明 MiAirDrop 为什么要用 `injectrc` 让 init 托管服务：为了拿到正确的域，但**仍然无法变成 VINTF 声明**，所以它同样依赖 getService 回退。

---

## 3. `libxos.so`：小米的 AWDL 引擎确实基于 OWL，而且支持多信道

关键字符串：

```
[wonder][ven_cmd] SET_FREQUENCY:freq=%uMHz,bandwidth=%u
[wonder][ven_cmd] BSSID filter enabled: true
OWL_mDNS ...                       ← 直接坐实 OWL 派生（与 houji 的符号推断一致）
Cannot inject frames on channel %d, try ... (6, 49, or 149)
Unsupported channel %d (use 6, 44, or 149)
channel %d is not available, switch to channel %d
switch channel to %d (slot %d)
channel_hopping
RUNNING channel=%d peers=%d evloop=%s
_airdrop._tcp.local / _airdrop._udp.local
wonder0 / xos0
```

**三个结论**：
1. 引擎通过 **nl80211 vendor 命令**（`wonder` ven_cmd）控制信道/过滤/固定速率 —— 与 MiAirDrop `wonder_wire.h` 里那套枚举同源。
2. 它支持 **6 / 44 / 149 三个社交信道 + channel hopping**，而 **MiShare 的 Java 层把 start 信道写死 149**；
   也就是说 AWDL 的跳频是**在引擎内部**完成的，MiShare 只关心"起始信道"。
   （MiAirDrop 的 OWL 移植是固定 149 → 这是它吞吐/发现不如原厂的潜在原因之一。）
3. `libxos.so` 里**没有** NetworkAgent 相关字符串 → 注册网络确实是 **MiShare（Java）做的**，不是服务做的。

---

## 4. `wonder.ko`：就是 AOSP 那个驱动

```
description: Google Wonder Virtual mac80211 Driver
author:      Google Android WiFi Team
softdep:     pre: mac80211 cfg80211
alias:       of:N*T*Cgoogle,wonder-drv-v1
parm:        physical_name
vermagic:    6.18.21-android17-5-g6d7e0134c093-mi-4k
```

- 与 MiAirDrop 的 `kernel/wonder/main.c` 同源（`google,wonder-drv-v1`）。
- **小米 18 的内核是 6.18.21**（不是 6.6 也不是 6.12）→ 它的 `wonder.ko` 不能直接用于 haotian（6.6）。
- 但它证明了：**consumer 侧就是 AOSP 驱动 + `physical_name` 参数**，我们要做的移植路径与 MiAirDrop 一致。

---

## 5. `qca_cld3_wcn7750.ko`：provider 是编进驱动的，没有 `pt_*` 参数

```
所有 parm 只有: country_code / enable_11d / enable_dfs_chan_scan /
                qdf_log_* / prealloc_disabled
（没有任何 pt_ / wonder_ 参数）
```

但符号/字符串里有一整套 wondertap 实现：

```
wlan_drv_wondertap_ops            wlan_drv_wondertap_priv
__wlan_hdd_create_wondertap_intf  __wlan_hdd_start_wondertap_intf
__wlan_hdd_stop_wondertap_intf    __wlan_hdd_set_wondertap_channel
__wlan_hdd_wondertap_set_fixed_tx_rate / set_tx_rate_mask
hdd_wondertap_get_tsf_resp_cb     pld_set_vendor_wonder_priv_data
core/hdd/src/wlan_hdd_wondertap.c
"%s: peer registration failed for wondertap:%d"
"%s: TDLS offchannel disallowed: wondertap concurrency"
```

**含义**：
- 小米的做法是**在驱动里原生实现 wondertap 接口**（一个 `wlan_hdd_wondertap.c` + DP 层钩子），
  不依赖 MiAirDrop 那种 `pt_remote_multi` / `pt_tx_ampdu` 一堆模块参数。
- 这解释了为什么 MiAirDrop 要自己发明 `pt_*` 参数：他们拿不到小米的驱动源码，只能"外挂"等价能力。
- 对 haotian 的意义：我们**没有** peach 平台 6.6 的驱动源码补丁，所以只能走 MiAirDrop 的"外挂 provider"路线，
  接口契约（ven_cmd 枚举 + wondertap ops）可以照 `libxos.so` 的用法反推。

---

## 6. 这些发现对 C3 的直接影响

| 问题 | 真实实现的做法 | 我们的做法 |
|---|---|---|
| 谁注册 `xos0` 的 NetworkAgent | **MiShare（Java）** | MiShare 在 haotian 没权限 → 由 root 守护代注册 + LSPosed 认领（已写好在 `m1-stub/netagent`） |
| 服务怎么被找到 | VINTF 声明的 lazy HAL | 手动 `addService` + `getService` 回退 + sepolicy |
| 服务权限 | uid system + NET_ADMIN/NET_RAW | 我们 uid root，权限更宽，但要自己保证 SELinux 不下放过多 |
| 信道 | 引擎内部 6/44/149 跳频，Java 只给起始 149 | 先用固定 149，后续再考虑跳频 |

---

## 7. 下一步可做（离线）

1. **反汇编 `libxos.so` 的 ven_cmd 调用点**，把 `wonder_wire.h` 的枚举值/参数布局与真实实现对齐（确认 SetFrequency 的 bw 单位、filter 结构）。
2. **对比 `DomesticXOsComm` 的 AIDL 方法表**，确认 `startDomestXOsComm` 之外还有哪些方法（我们只需实现三个，但确认一下有没有 `setChannel` 之类）。
3. **拿 madrid（18 Pro Max）的 `vendor_dlkm`** 交叉验证 CNG provider 是否同构（可选）。
4. **等 S26U 固件**（GNG + passthru）——这是唯一能真正跑起来的固件候选。
