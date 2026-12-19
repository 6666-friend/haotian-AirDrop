# 构建环境与源码准备状态

> 更新于 2026-12-12 17:0x　环境：WSL2 Ubuntu 24.04（10 核 / 15 GB RAM）

---

## 1. 磁盘与文件系统（已纠正）

| 位置 | 介质 | 可用 | 用途 |
|---|---|---|---|
| **H:** | SSD | 110 GB | **WSL 的 `ext4.vhdx` 在这里**（`H:\wsl\Ubuntu`）→ 构建树放 `~/build` |
| G: | SSD | 16 GB | 固件包原位置 |
| L: | **机械盘** | 62 GB | ❌ 不用（太慢，Bazel 会在上面卡死） |
| C: | SSD | 29 GB | 系统盘，不动 |

**关键教训**：按 [WSL 文件系统文档](https://learn.microsoft.com/zh-cn/windows/wsl/filesystems)，
跨文件系统（`/mnt/*` → 9p）访问很慢，且符号链接/权限语义不完整；
Bazel/Kleaf 这类构建**必须**放在 Linux 原生文件系统里（`~/build`）。

> 此前的两个错误判断已纠正：
> ① 误以为 vhdx 在 C:（实际在 H:）；
> ② 一度把构建树放到 `/mnt/l`（机械盘 + 9p，双重慢）。


---

## 2. WLAN 源码：**已拿到且补丁 100% 干净应用**

```bash
~/build/wlan-popsicle        # MiCode/vendor_qcom_opensource_wlan @ popsicle-w-oss
HEAD = 36df473046706a5259942e1bf7222108dbbb860f
     = MiAirDrop kernel/sources.conf 里 wlan.patch 的基线提交（逐字节一致）
代码内版本串 5.2.1.137C        # 本机驱动是 5.2.1.119O，同一条 5.2.1 线
```

`git apply --check kernel/patches/wlan.patch` → **97 个文件全部干净**：

```
qcacld-3.0/core/wma/{inc,src}/wma_wonder_*.{c,h}     新增 Wonder passthru 实现
qcacld-3.0/core/wma/inc/miairdrop_wonder_wire.h       ← ven_cmd 接口定义
qca-wifi-host-cmn/wmi/inc/miairdrop_wonder_{control,nss}.h
qca-wifi-host-cmn/dp/...                             DP 层钩子（TX/RX/peer）
platform/cnss2/main.c                                cnss2 侧挂接
```

已应用并提交到分支 `airdrop-wonder`（commit `f8857a3`）。

> **意义**：W2（provider）从"3–6 周移植"降级为"打补丁 + 适配 6.6 内核 API + 编译"。

---

## 3. 内核源码

已克隆 `MiCode/Xiaomi_Kernel_OpenSource @ dada-v-oss`（SM8750 / Android 15）到 `/mnt/l/airdrop-build/kernel-dada`。

```
Makefile: VERSION=6 PATCHLEVEL=6 SUBLEVEL=30      → Linux 6.6.30
```

⚠️ **KMI 匹配问题**：本机 `qca_cld3_peach_v2.ko` 的 vermagic 是
`6.6.57-android15-8-4k`（KMI = android15-8），而 dada 分支是 6.6.30。
- 若直接编，产出的模块 vermagic 不匹配 → `insmod` 会被拒。
- 应对顺序：① 先编出来看实际 vermagic；② 不匹配则改用 AOSP GKI `android15-6.6` 的 `android15-6.6.57` 头文件；
  ③ 最后手段是 `ksud insmod`（自带 kallsyms 解析，可绕过部分版本检查）。

用途：`Module.symvers`、内核头文件、`platform/cnss2` 等编译依赖。


---

## 4. 三星 AP：**下载不完整，需重下**

```
AP_S9480ZCS6AZK3_…tar.md5   9,485,727,607 bytes (8.83 GiB)   ← 实际
tar 里声明的 super.img.lz4 = 13,240,321,715 bytes (12.33 GiB)
缺口 ≈ 3.5 GiB
```

判断依据：
1. AP 只有 8.83 GiB，**装不下** 12.33 GiB 的成员 → 必然截断。
2. `tar -xf` 报 `Truncated tar archive detected`（真错误，不是 md5 尾巴）。
3. 尾部 64 字节是二进制垃圾，**没有** 32 位十六进制 md5 → 不是完整的 `.tar.md5`。
4. 解出的 `super.img.lz4` 是稀疏文件（尾部全 0），`lz4 -d` 在 **213 MiB** 处报
   `ERROR_maxBlockSize_invalid` —— 典型"断点续传留下空洞"的表现。

### 正确的文件应该

| 检查 | 期望 |
|---|---|
| 文件大小 | **≥ 12.33 GiB**（约 13.24 GB 十进制） |
| 尾部 32 字节 | 32 个十六进制字符（md5） |
| `tar -tvf` | 无 `Truncated` 警告 |

> 建议用支持续传的下载器（IDM / aria2 / 浏览器直下）重下，并核对站点给的 MD5。

### 不影响当前工作

驱动侧（WLAN 源码 + patch + 内核编译）**不依赖**这份固件；可以先用本机原厂固件做 `insmod` bring-up，
等固件重新下好再做 passthru 验证。


---

## 5. 首次编译进展（2026-12-12 17:15）

### 已打通

| 步骤 | 结果 |
|---|---|
| 工具链 | `aarch64-linux-gnu-gcc 13.3`、`pahole 1.25`、`bc`、`lz4` ✅ |
| 内核配置 | `gki_defconfig` + `vendor/dada_consolidate.config` ✅（7900 行 .config） |
| `modules_prepare` | ✅ 2m24s，release = `6.6.30-4k-gafb5a488a44e-dirty` |
| WLAN 源码 + MiAirDrop 补丁 | ✅ 97 文件干净应用 |

**过程中要修的坑（已处理）**：
- 小米内核仓库缺 vendor 子目录：`drivers/misc/hwid/Kconfig`、`drivers/power/supply/mca`（悬空符号链接指向 `vendor/xiaomi/proprietary/`）→ 已用 stub 目录替代。
- `net/cnss2.h` 在内核树里不存在，实际在 `wlan/platform/inc/` → 已 symlink 到 `$O/include/net/`。

### 卡住的地方：legacy `make M=` 路径走不通

```
fatal error: mac_descriptors/rx_attention.h: No such file or directory
cc1: all warnings being treated as errors      ← 即使 CONFIG_WERROR=n 仍然生效
```

驱动依赖 Qualcomm 私有的 include 布局和一大串 `-Wno-*` 标志，legacy 路径要手工补齐几十个变量 —— 这是条深坑。

### 决定：改用 Bazel/DDK（MiAirDrop 的路径）

MiAirDrop 的 `kernel/build.sh` 用的是：

```
tools/bazel build //vendor/qcom/opensource/wlan/qcacld-3.0:canoe_perf_qca_cld_peach-v2
```

其中 `canoe` 是 17 Pro Max 的 SoC；**haotian 是 `sun`**（`ro.board.platform=sun`），
而 WLAN 源里正好有 `sun_consolidate_peach-v2_defconfig` → 我们的目标应是
**`sun_perf_qca_cld_peach-v2`**。

需要按 MiAirDrop `kernel/setup.sh` 的方式拉齐：`kernel/superproject`、`build/kernel`、
`bazel_common_rules`、`soc-repo`（Xiaomi 内核）、`wlan`、`data-kernel`、`dataipa`、
`datarmnet-ext`、`securemsm-kernel`。预估 **40–60 GB**（L: 还有 92 GB）。

> 注意：DDK 构建还要处理 `miairdrop-stock-abi` 那类"用原厂 cfg80211/cnss2 symvers"的问题
> （MiAirDrop 在 `wlan_qcacld3_modules.bzl` 里对 `canoe/perf/peach-v2` 做了替换），
> 我们对应要改成 `sun/perf/peach-v2`。

---

## 7. 当前卡点（2026-12-12 18:45）

| 路径 | 状态 | 阻塞原因 |
|---|---|---|
| **Kleaf/Bazel**（MiAirDrop 的路） | ⛔ 缺 2 个 prebuilt | `prebuilts/clang`(≈4 GB)、`prebuilts/rust` 从 `android.googlesource.com` 拉不下来 |
| **legacy `make M=`** | ⚠️ 能编到 `wlan_hdd_assoc.o` | 之后出现大量 `incomplete type` / 未知类型错误 —— 缺 DDK 的配置生成（`*_defconfig_generate_*`） |

网络情况：
- `git ls-remote` 到 googlesource 正常；大文件传输常 `gnutls_handshake failed` / `SSL_ERROR_SYSCALL`
- **清华 TUNA 镜像可访问**（`https://mirrors.tuna.tsinghua.edu.cn/git/AOSP/...`），但 `submodule update` 与按 SHA fetch 都失败

### 需要的解法（任选其一）

1. **给个代理**（`export https_proxy=...`），我把 googlesource 的 prebuilt 拉全；
2. 手动下载 prebuilt clang 包放到 `~/build/superproject/prebuilts/clang/host/linux-x86/`（约 4 GB）；
3. 接受 legacy 路径：继续逆向 DDK 的 config 生成（工作量较大，但不需要网络）。

### legacy 路径已解决的坑

| 坑 | 解法 |
|---|---|
| `net/cnss2.h` 缺失 | `wlan/platform/inc/*.h` symlink 到 `$O/include/net/` |
| `mac_descriptors/rx_attention.h` 缺失 | `fw-api/mac_descriptors` → `fw-api/hw/peach/v2`（两个 -I 根各放一份） |
| `-Werror` 历史告警 | `KCFLAGS="-Wno-error"` |
| 内核树 vendor 悬空符号链接 | `mca`/`hwid` stub |


按 MiAirDrop `kernel/setup.sh` 的流程，但把 Android 16 / 6.12 换成本机的 **Android 15 / 6.6**：

| 组件 | MiAirDrop（17 Pro Max） | 我们（haotian） |
|---|---|---|
| superproject | `common-android16-6.12-2025-06` | **`common-android15-6.6-2025-06`**（克隆中） |
| soc-repo | Xiaomi 内核 @ `45705be1…` | Xiaomi `dada-v-oss`（6.6.30）或 `xuanyuan-v-oss` |
| wlan | MiCode wlan @ `36df473` + `wlan.patch` | **同一个 commit、同一个补丁**（已验证 100% 干净） |
| Bazel 目标 | `canoe_perf_qca_cld_peach-v2` | **`sun_perf_qca_cld_peach-v2`** |
| SoC | canoe（SM8850） | **sun**（SM8750，`ro.board.platform=sun`） |

已开始：`git clone --depth 1 -b common-android15-6.6-2025-06 kernel/superproject` + submodule（数十 GB，落 `/mnt/l/airdrop-build/superproject`）。

预估磁盘：40–60 GB（L: 现有 102.7 GB）。



---

## 6. 风险记录

| 风险 | 现状 |
|---|---|
| C: 空间不足 | 已规避（大文件全部走 L:） |
| 6.6 vs 6.12 API 差异 | 未知量，首次编译后见分晓 |
| 驱动版本 5.2.1.137C vs 设备 5.2.1.119O | 同 5.2.1 线，差异应在可控范围；若固件/驱动 ABI 不匹配，用设备原厂固件先跑 |
| S26U 的 WLAN 固件是否在 vendor | 待 super 解包确认（CP 里没有） |
