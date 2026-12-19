# 内核模块构建手册（haotian / WLAN + Wonder）

> 目标：为 **haotian（Xiaomi 15 Pro）** 生成可加载的 `qca_cld3_peach_v2.ko` 与 `wonder.ko`。
> 本文是实现后的完整复现步骤，已验证产出两个模块（modpost 零错误）。
> 记录时间：2026-12-13。

---

## 0. 为什么是这套方案

设备内核 `6.6.118-android15-8`，但整套 vendor 模块是 `6.6.57` 时代构建的；
内核在 `CONFIG_MODVERSIONS=y` 下**不比较 vermagic 的版本号段**，ABI 完全由符号 CRC 决定。

因此正确基准是 **GKI 6.6.57 源码**（KMI `android15-8`），而不是小米的厂商树：

| 方案 | 结论 |
|---|---|
| Kleaf（MiAirDrop 原方案） | ❌ `kleaf-scripts/` 只存在于小米 `popsicle-w-oss`(6.11/6.12)，6.6 分支都没有 |
| 小米厂商树 `dada-v-oss` | ❌ 只有 6.6.30，且无 Kleaf 脚手架 |
| **GKI 6.6.57 + legacy make** | ✅ 本手册 |

---

## 1. 关键版本与提交

| 组件 | 值 |
|---|---|
| GKI 内核 | `kernel/common` @ `2b4b9862d080cbbe0f7477bbfe18bb1ab688220e` |
| 该提交来自 | superproject 分支 `common-android15-6.6-2024-12`（`SUBLEVEL=57`，`KMI_GENERATION=8`） |
| clang | `prebuilts/clang/host/linux-x86/clang-r510928`（clang 18.0.0） |
| WLAN 驱动 | `vendor/qcom/opensource/wlan` @ `36df473046706a5259942e1bf7222108dbbb860f` + MiAirDrop `wlan.patch` |
| 打补丁后 | 分支 `airdrop-wonder` @ `f8857a3` |
| wonder 源码 | MiAirDrop `kernel/wonder/`（已移植到 6.6，见 §7） |

---

## 2. 目录前提

```
~/build/
├── gki-6.6.57/        GKI 源码（git，浅克隆到指定提交）
├── out-gki/           构建输出（主）
├── out-vmlinux/       生成的 vmlinux.symvers 来源
├── superproject/      Kleaf superproject（只为拿 prebuilts/clang）
├── wlan-popsicle/     已打 MiAirDrop wlan.patch 的 WLAN 源
├── wonder-6.6/        已移植的 wonder（由 port-wonder-66.sh 生成）
├── miairdrop-ref/     MiAirDrop 参考仓库
├── allmods/           从设备拉下的 399 个原厂模块
├── stock-abi/         CRC 表中间产物
├── fragments/         配置片段
└── ko-out/            成品 .ko
```

全部在 **H: 上的 SSD**。不要在 `/mnt/*` 上构建（9p 语义与性能都不行）。

---

## 3. 一次性准备

### 3.1 拉取 GKI 6.6.57

```bash
bash tools/fetch-gki-6567.sh
```

脚本做的事：
1. 在 superproject 里 `git fetch --depth 1 origin common-android15-6.6-2024-12`
2. `git ls-tree FETCH_HEAD common` 取 `common` 的 gitlink SHA（= `2b4b9862d080…`）
3. 以该 SHA 浅克隆 `kernel/common` 到 `~/build/gki-6.6.57`

### 3.2 prebuilts（若缺）

```bash
bash tools/fetch-prebuilts.sh
```

拉 `prebuilts/clang/host/linux-x86`（3.9 G）与 `prebuilts/rust`（2.3 G）。
TUN 代理下 `git` 走 HTTP/2 会偶发 `gnutls_handshake() failed`；脚本已设置
`http.version=HTTP/1.1` 并带 3 次重试。

---

## 4. 把 WLAN 源挂进内核树

qcacld 的 Kconfig 不在内核树里，`olddefconfig` 会把它当未知符号删掉，
所以必须把目录与 Kconfig 接进树（**只接 Kconfig，不动 Makefile**，仍然走外部 `M=` 构建）：

```bash
G=~/build/gki-6.6.57 ; W=~/build/wlan-popsicle
ln -sfn $W/qcacld-3.0 $G/drivers/staging/qcacld-3.0
ln -sfn $W/fw-api     $G/drivers/staging/fw-api
ln -sfn $W/platform   $G/drivers/staging/platform

cat >> $G/drivers/staging/Kconfig <<'EOF'

# AirDrop: Qualcomm WLAN driver (out-of-tree, built as module)
source "drivers/staging/qcacld-3.0/Kconfig"
EOF

# qcacld 的 Kbuild 会在 $(srctree)/device/misc/hwid 找 hwid.h（小米未公开）
mkdir -p $G/device/misc/hwid
cp $G/drivers/misc/hwid/hwid.h $G/device/misc/hwid/hwid.h
```

`hwid.h` 来自 MiAirDrop `xiaomi-kernel.patch`（可用 `tools/add-hwid.sh` 自动完成）。
注意该头文件是**桩**（原作者标注 "analysis-only … no resulting module is loadable"）；
设备上 `get_hw_country_version` 由 `hwid` 模块真实导出，所以链接没问题。

---

## 5. 配置

### 5.1 片段（`~/build/fragments/`）

```sh
# 00-haotian-localversion.fragment
CONFIG_LOCALVERSION="-android15-8-4k"
# CONFIG_LOCALVERSION_AUTO is not set

# 10-mac80211.fragment
CONFIG_CFG80211=m
CONFIG_MAC80211=m
CONFIG_MAC80211_MESH=y
CONFIG_RFKILL=y

# 99-qcacld-module.fragment
CONFIG_QCA_CLD_WLAN=m
CONFIG_ARM_SMMU=y
# CONFIG_DYNAMIC_DEBUG is not set
# CONFIG_DEBUG_INFO is not set
# CONFIG_DEBUG_INFO_BTF is not set
# CONFIG_DEBUG_INFO_BTF_MODULES is not set
```

> `CONFIG_DEBUG_INFO is not set` 实际未生效（与 `DEBUG_INFO_NONE` 选项互斥），
> 但 `DEBUG_INFO_BTF*` 关掉就够了——否则 pahole 会在 `DW_ATE_unsigned_512` 上失败。
> 调试信息在打包前用 `llvm-strip --strip-debug` 去掉。

### 5.1.1 ★★ 必须与设备「模块构建配置」一致，而不只是 `/proc/config.gz`

**这是最容易踩、也最贵的坑。** 内核里凡是 `#ifdef CONFIG_xxx` 包在**结构体成员**上的地方，
配置不同 → 结构体布局不同 → 跨模块调用时字段全部错位，**符号 CRC 还照样对得上**
（CRC 只校验符号原型，不校验结构体）。

设备的 `/proc/config.gz` 是 **GKI 内核镜像**的配置（`CONFIG_CFG80211 is not set`），
而 `/vendor_dlkm` 里的模块是**用 vendor 配置**编的。两者不同，必须按后者来对齐。

已知两处（都实测踩过）：

| 配置项 | 影响的结构体 | 症状 |
|---|---|---|
| `CONFIG_DEBUG_INFO_BTF_MODULES` | `struct module`（+16 字节） | `insmod` 直接 panic 在 `mod_sysfs_setup` |
| `CONFIG_NL80211_TESTMODE` | `struct cfg80211_ops`（+2 指针 = 16 字节） | `wiphy_register` 返回 `-EINVAL`，伴随几个假 WARN |

**怎么判断设备用的是哪种配置**：直接看原厂模块的符号/字符串，比猜快得多。

```bash
# CONFIG_NL80211_TESTMODE：有 nl80211_testmode_do 就说明是 y
readelf -sW /mnt/g/airdrop/artifacts/device/stko/cfg80211.ko | grep -i testmode
#   → nl80211_testmode_do / nl80211_testmode_dump 存在  ⇒ 设备是 y

# 原厂 qca_cld3 里也有对应证据（qcacld 的 Kbuild 直接吃内核配置）
readelf -sW .../qca_cld3_peach_v2.ko | grep -i testmode
#   → wlan_hdd_cfg80211_testmode 存在
```

**最硬的验证**：比较原厂模块和自编模块里同一个表的大小与槽位偏移。

```bash
tools/verify-ops-offsets.sh /path/to/qca_cld3_peach_v2.ko 0x310=start_nan 0x328=del_nan_func
# 原厂：ops size=0x408 (129 slots)，+0x310 → wlan_hdd_cfg80211_start_nan
# 错误：ops size=0x3f8 (127 slots)，+0x300 → wlan_hdd_cfg80211_start_nan
```

打开方式（注意 `syncconfig` 不能省）：

```bash
$G/scripts/config --file $OUT/.config -e NL80211_TESTMODE
make -s -C $G O=$OUT ARCH=arm64 LLVM=1 olddefconfig
make -s -C $G O=$OUT ARCH=arm64 LLVM=1 syncconfig     # ★ olddefconfig 不更新 autoconf.h
grep NL80211_TESTMODE $OUT/include/generated/autoconf.h   # 必须有 #define ... 1
```

### 5.1.2 排查方法：设备 vs 本地的函数反汇编对照

同一函数在两个 build 里指令序列几乎一模一样，只有「字段偏移」会不同，
所以把两个 `cfg80211.ko` 的 `wiphy_register` 并排反汇编，差异一眼可见：

```bash
tools/disasm-nan-check.sh          # 打印设备 / 本地 wiphy_register 的 +0x150..+0x1c0
tools/cmp-nan-check.sh             # 只比符号地址和大小
```

设备期望的 `cfg80211_ops` 槽位（从 `wiphy_register` 反汇编读出，可用
`readelf -sW` + `wlan_hdd_cfg80211_ops` 的重定位表双向确认）：

| 偏移 | 字段 |
|---|---|
| `0x2a0` | `set_mac_acl` |
| `0x310` | `start_nan` |
| `0x318` | `stop_nan` |
| `0x320` | `add_nan_func` |
| `0x328` | `del_nan_func` |
| `0x330` | `nan_change_conf` |

`struct cfg80211_ops` 总大小必须是 **0x408（129 个指针槽）**。

### 5.1.3 源码不需要任何补丁

布局对齐之后，**qcacld 源码保持原厂状态即可**。之前为了绕 WARN 加的
「删 `max_acl_mac_addrs`」「强制 `nan_supported_bands`」全部撤销——
那些 WARN 都是错位造成的假象。

### 5.2 应用配置

```bash
G=~/build/gki-6.6.57 ; OUT=~/build/out-gki ; FRAG=~/build/fragments
CL=~/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin
export PATH=$CL:$PATH
export LOCALVERSION=          # ★ 必须导出（哪怕为空），否则 setlocalversion 追加 '+'

make -s -C $G O=$OUT ARCH=arm64 LLVM=1 gki_defconfig

# 顺序有意义：qcacld 片段在前，本地版本号最后压上
$G/scripts/kconfig/merge_config.sh -m -O $OUT $OUT/.config \
  $W/qcacld-3.0/configs/sun_gki_peach-v2_defconfig \
  $W/qcacld-3.0/configs/sun_consolidate_peach-v2_defconfig \
  $FRAG/10-mac80211.fragment \
  $FRAG/00-haotian-localversion.fragment
make -s -C $G O=$OUT ARCH=arm64 LLVM=1 olddefconfig
make -s -C $G O=$OUT ARCH=arm64 LLVM=1 prepare

cat $OUT/include/config/kernel.release     # 必须是 6.6.57-android15-8-4k（无 '+'）
```

若 `kernel.release` 带 `+`，用 `tools/fix-kernelrelease.sh`：删掉
`$OUT/include/config/kernel.release` 与 `$OUT/include/generated/utsrelease.h` 后重跑 `make prepare`。

---

## 6. 生成 ABI 表（三步）

模块要能加载，`module.modpost` 需要每个导入符号的 **CRC**。分三步凑齐。

### 6.1 从设备原厂模块取权威 CRC

```bash
# 设备侧：打包全部 vendor 模块
adb shell su -c 'tar cf /data/local/tmp/allmods.tar -C /vendor_dlkm/lib/modules .'
adb pull /data/local/tmp/allmods.tar G:\airdrop\artifacts\device\allmods.tar

bash tools/gen-symvers-allsystem.sh          # 解包 + 提取 __versions
# → ~/build/stock-abi/combined-all.symvers  (4473 个符号)
```

原理：每个模块的 `__versions` 段记录了它**导入**的每个符号的 CRC，
399 个模块取并集就覆盖了设备实际 ABI 的绝大部分。
脚本：`m1-stub/make-stock-abi.py`（用 `llvm-objcopy --dump-section __versions=` 后按
`struct modversion_info { unsigned long crc; char name[56]; }` 解析）。

### 6.2 本地 GKI 构建补齐导出表

设备模块不会导入「只有我们才用到」的符号（如 `mac80211` 的导出），所以本地建一遍：

```bash
bash tools/build-vmlinux-symvers.sh     # out-vmlinux/vmlinux.symvers   (15962)
bash tools/build-mac80211-symvers.sh    # out-gki/Module.symvers        (16784)
```

### 6.3 合并成唯一主表

```bash
bash tools/make-primary-symvers.sh
```

规则：**设备值优先**，其余用本地 GKI 值补齐；结果直接**覆盖** `$OUT/Module.symvers`
（18,516 个符号）。

> 不要再用 `KBUILD_EXTRA_SYMBOLS` 传第二份表 —— modpost 会报 `exported twice`。

合并时统计到 **335 个符号两边 CRC 不同**（`cfg80211`/`cnss2`/`ipam` 等厂商模块），
全部被设备值覆盖。另有一次独立交叉验证：两者交集的 **2605 个符号 CRC 100% 一致**。

---

## 7. wonder 移植到 6.6

wonder 是照 **6.11+/6.12 的 mac80211 API** 写的（GKI 6.6.57 的 mac80211 里
`"wonder"` 零出现）。差异只有 5 处，`tools/port-wonder-66.sh` 自动处理
（每次从 `miairdrop-ref` 重新复制，幂等）：

| # | 6.11+ 写法 | 6.6 适配 |
|---|---|---|
| 1 | `(const void __iftd __force *)` ×2 | 去掉注解，改 `(const void *)` |
| 2 | `ieee80211_emulate_{add,remove,change}_chanctx` ×3 | 三个 ops 置空；`add/remove/change_chanctx` 全为 NULL 时 mac80211 自己走同一套模拟 |
| 3 | `platform_driver.remove` 返回 `void` | 改回 `int` + `return 0` |
| 4 | `proc_handler` 收 `const struct ctl_table *` | 改回非 const |
| 5 | `ieee80211_ops.stop(hw, bool suspended)` | 改回单参数 |

此外 `wlan_hdd_wondertap.c` 里的 `cnss_set_vendor_wonder_priv_data` 在整棵 WLAN 树里
**没有实现**（源码注释称 CNSS 恒返回 0），用 `tools/patch-wondertap-stub.sh` 改成本地 no-op。

---

## 8. 编译

### 8.1 qca_cld3

```bash
bash tools/build-with-stock-abi.sh
```

等价命令：

```bash
make -C $G O=$OUT ARCH=arm64 LLVM=1 \
  M=$W/qcacld-3.0 \
  MODNAME=qca_cld3_peach_v2 \
  WLAN_ROOT=$W/qcacld-3.0 \
  WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API=$W/fw-api \
  WLAN_PLATFORM_INC=$W/platform/inc \
  CONFIG_QCA_WIFI_ISOC=0 \
  CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error" \
  -j$(nproc) modules
```

要点：
- `WLAN_COMMON_ROOT=cmn` 实际指向符号链接 `qcacld-3.0/cmn -> ../qca-wifi-host-cmn`
- `MODNAME` 决定模块名与 `-DKBUILD_MODNAME`，必须是 `qca_cld3_peach_v2`（与原厂一致）
- `-DWLAN_DISABLE_EXPORT_SYMBOL` 意味着该模块**不导出任何符号**（无 ksymtab）

### 8.2 wonder

```bash
bash tools/build-wonder.sh        # 内部用 ~/build/wonder-6.6，CONFIG_ANDROID_WONDER=m
```

---

## 9. 校验

```bash
bash tools/final-verify.sh
```

检查项：

| 项 | 期望 |
|---|---|
| `modinfo` vermagic | `6.6.57-android15-8-4k SMP preempt mod_unload modversions aarch64` |
| 模块名 | `qca_cld3_peach_v2` / `wonder` |
| `__versions` 条目 | 547 / 112 |
| modpost | 无 `ERROR` 行 |

`nm -u` 列出的几百个符号是**正常的外部引用**，不代表未解析；判断标准是 modpost 是否报错。

---

## 10. 错误 → 修复 对照表

| 现象 | 根因 | 修复 |
|---|---|---|
| `kernel.release` 末尾多 `+` | `LOCALVERSION` 未设为环境变量 | `export LOCALVERSION=` |
| 一个文件都不编 | `olddefconfig` 删掉了 `CONFIG_QCA_CLD_WLAN` | 把 qcacld 的 Kconfig source 进树（§4） |
| `qdf_iommu_domain_get_attr` 未声明 | `IS_ENABLED(CONFIG_ARM_SMMU)` 为假 | `CONFIG_ARM_SMMU=y` |
| `hwid.h: No such file` | Kbuild 找 `$(srctree)/device/misc/hwid` | 建目录并放头文件（§4） |
| `wlan_op_mode_passthrough` 未声明 | 受宏保护 | `CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y` |
| `cnss_set_vendor_wonder_priv_data` undefined | 全仓无实现 | 改成本地 no-op |
| `parse error in symbol dump file` | symvers 只有 4 列 | 补第 5 列（namespace，可为空） |
| `exported twice` | `Module.symvers` 与 `EXTRA_SYMBOLS` 同时提供 | 合并成一张表覆盖主表 |
| `DW_ATE_unsigned_512 / BTF` | pahole 不支持 512 位整型 | 关 `DEBUG_INFO_BTF*` |
| `gnutls_handshake() failed` | TUN 下 git 走 HTTP/2 | `http.version=HTTP/1.1` |
| WSL 里 `adb devices` 为空 | Windows adb server 独占设备 | 用 Windows adb；设备端命令 push 脚本再跑 |

---

## 11. 产物

| 文件 | 大小 |
|---|---|
| `G:\airdrop\artifacts\build\qca_cld3_peach_v2.ko` | 20.5 MB（已 strip） |
| `G:\airdrop\artifacts\build\wonder.ko` | 0.1 MB（已 strip） |
| `~/build/ko-out/*.ko.debug` | 未 strip 版本 |

**尚未在设备上加载过。** 实测步骤与风险见 `docs/HANDOVER-2026-12-13.md` §6。
