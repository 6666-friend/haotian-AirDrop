# 脚本索引（`G:\airdrop\tools\`）

> ★ = 主线必需；⚙ = 诊断/调研用（一次性，可删）；🕘 = 旧方案遗留。

所有 `.sh` 都是**在 WSL 里**执行：`wsl bash /mnt/g/airdrop/tools/<name>.sh`
（原因：PowerShell 会吃掉 `wsl bash -c "..."` 里的引号与 `$`，一律写成文件再跑）

---

## 1. 取源与环境

| 脚本 | 说明 |
|---|---|
| ★ `fetch-prebuilts.sh` | 拉 Kleaf 的两个 prebuilt（clang 3.9 G + rust 2.3 G），带重试与 `http.version=HTTP/1.1` |
| ★ `fetch-gki-6567.sh` | 从 superproject 解析 `common` gitlink，浅克隆 GKI 6.6.57 到 `~/build/gki-6.6.57` |
| ⚙ `prebuilt-prep.sh` | 设置 git 配置并核对所需 prebuilt 的提交号 |
| ⚙ `git-diag.sh` | 诊断 TUN 下 git 的 TLS 问题（v4/v6、http2、MTU） |
| ⚙ `proxy-check.sh` | 代理连通性、DNS 假 IP、git ls-remote 测试 |

---

## 2. 内核树准备

| 脚本 | 说明 |
|---|---|
| ★ `hook-qcacld-kconfig.sh` | 把 qcacld/fw-api/platform 链进内核树并 source 其 Kconfig（否则 `olddefconfig` 删符号） |
| ★ `add-hwid.sh` | 从 `xiaomi-kernel.patch` 取出 hwid 头文件，放到 Kbuild 期望的 `device/misc/hwid/` |
| ★ `fix-kernelrelease.sh` | 修掉 `kernel.release` 末尾的 `+`（`LOCALVERSION` 未设置导致） |
| ⚙ `gki-prepare.sh` | 首次 `gki_defconfig` + 合并 qcacld 片段 + `modules_prepare`（旧流程，已被 §3 取代） |
| ⚙ `dump-build-state.sh` | 打印当前片段内容、树挂接状态、关键 CONFIG 值 |

---

## 3. ABI 表（CRC）生成

| 脚本 | 说明 |
|---|---|
| ★ `gen-symvers-allsystem.sh` | 解包 `allmods.tar`，对 399 个原厂模块提取 `__versions` → `combined-all.symvers`（4473） |
| ★ `build-vmlinux-symvers.sh` | 纯净 `gki_defconfig` 构建 vmlinux → `vmlinux.symvers`（15962） |
| ★ `build-mac80211-symvers.sh` | 打开 `CFG80211/MAC80211` 编译全部模块 → 主表（16784，含 mac80211 导出） |
| ★ `make-primary-symvers.sh` | **设备值优先**合并成唯一主表，直接覆盖 `$OUT/Module.symvers`（18516） |
| ⚙ `gen-stock-symvers.sh` | 早期版本：只处理 3 个模块 |
| ⚙ `gen-stock-symvers-all.sh` | 早期版本：处理 22 个模块 |
| ⚙ `merge-symvers.sh` | 对比本地 vmlinux 与设备表，统计 CRC 一致率（得出 2605/2605 = 100%） |
| ⚙ `verify-ko-versions.sh` | 抽查成品 `.ko` 的 `__versions` CRC 是否等于设备值 |
| ⚙ `strip-and-inspect-ko.sh` | strip 调试信息并统计未定义符号 |

---

## 4. 编译与移植

| 脚本 | 说明 |
|---|---|
| ★ `build-with-stock-abi.sh` | **编译 `qca_cld3_peach_v2.ko`**（主线入口） |
| ★ `port-wonder-66.sh` | 把 wonder 从 6.11+ API 移植到 6.6（5 处修改，幂等，从 `miairdrop-ref` 重新复制） |
| ★ `build-wonder.sh` | **编译 `wonder.ko`** |
| ★ `patch-wondertap-stub.sh` | 把 `cnss_set_vendor_wonder_priv_data` 的 extern 改成静态 no-op |
| ★ `patch-qcacld-wonder-export.py` | **替代上一条**：把桩改成真存储 + 导出 `wondertap_provider_get()` |
| ★ `patch-wonder-direct-provider.py` | 改 `wonder-6.6/main.c`：无 DT 节点时直接绑定 qca_cld3（6 处 hunk，幂等） |
| ★ `final-verify.sh` | 重编 wonder + 校验两个模块（vermagic / 名字 / `__versions` 数）+ 拷到 Windows |
| ⚙ `finalize-and-build-wonder.sh` | 合并表 + 编 wonder 的组合脚本（已被 §3 取代） |
| 🕘 `build-qcacld-legacy.sh` | 旧版：`EXTRA_SYMBOLS` 方式，现会报 `exported twice` |
| 🕘 `build-qcacld-nomodpostwarn.sh` | 旧版：`KBUILD_MODPOST_WARN=1` 出 .ko 仅用于验证链路 |
| ⚙ `build-gki-modules.sh` | 在 `out-vmlinux`（纯净配置）编全部模块；**mac80211 未启用**，仅作参考 |
| ★ `rebuild-qcacld-chipname.sh` | 全量重编 qca_cld3（`make clean` + 重编），改配置/头文件后用 |
| ★ `rebuild-qcacld-incremental.sh` | 增量重编（不清），改单个 `.c` 后用，快很多 |
| ★ `enable-nl80211-testmode.sh` | 打开 `CONFIG_NL80211_TESTMODE`（对齐 `struct cfg80211_ops`，见手册 §5.1.1） |
| ★ `force-syncconfig.sh` | 强制 `make syncconfig` 刷新 `autoconf.h`（`olddefconfig` 不会刷） |
| ★ `verify-ops-offsets.sh` | **校验 `cfg80211_ops` 槽位**：`ops size=0x408`、`start_nan@0x310` |
| ⚙ `raw-ops-relocs.sh` | 打印 ops 结构体范围内原始重定位行（排查槽位错位） |

---

## 5. 设备操作

| 脚本 | 说明 |
|---|---|
| ⚙ `pull-stock.sh` | 在设备上把常用 vendor 模块拷到 `/data/local/tmp/stko`（12 个） |
| ⚙ `pull-stock2.sh` | 同上，22 个 |
| ⚙ `dev-probe.sh` | 设备信息总览（uname / release / 模块目录 / kallsyms / config.gz） |
| ⚙ `dev-probe2.sh` | 全量模块 vermagic 列表、FORCE_LOAD 等配置 |
| ⚙ `dev-check-exports.sh` | 检查 `dev_open` / `wireless_send_event` / `hwid` 等符号是否导出 |
| ★ `dev-cleanup.sh` | **清理设备 `/data/local/tmp`**（删 `allmods.tar` 190 MB 与 `stko/`） |
| ★ `dev-test-acl.sh` | 热切换：`rmmod` 原厂 → `insmod` 我们的 → 检查 wlan0，失败自动回滚 |
| ★ `dev-wifi-state.sh` | 看 `/sys/class/ieee80211`、`wiphy register` 日志、最近的 wifi 日志 |
| ★ `dev-check-warns.sh` | 汇总 dmesg 里所有 WARN/BUG + `iw scan` 是否可用 |
| ★ `dev-load-wonder.sh` | 加载 `wonder.ko` 并打印 `lsmod` / 接口 / wonder 日志 |
| ★ `dev-dt-wonder.sh` | 检查 DT 里是否有 wonder provider 节点、平台设备是否出现 |
| ★ `dev-wonder-iface.sh` | 查 `wonder` wiphy 能力、尝试建接口、看是否存活 |
| ★ `dev-pull-ramoops.sh` / `dev-ramoops-grep.sh` / `dev-ramoops-window.sh` | 从 `/sys/fs/pstore/console-ramoops-0` 取上次崩溃现场（整段 / 关键字 / 指定行窗口） |

> 这些脚本要在**设备上**执行：`adb push tools/dev-cleanup.sh /data/local/tmp/`
> 然后 `adb shell su -c 'sh /data/local/tmp/dev-cleanup.sh'`。

---

## 6. 调研与诊断（一次性）

### 6.0 离线二进制分析（2026-12-13 新增，**保留**）

不占设备、纯静态对比原厂模块，定位 ABI/布局问题效率最高。

| 脚本 | 说明 |
|---|---|
| ★ `cmp-nan-check.sh` | 对比设备/本地 `cfg80211.ko` 里 `wiphy_register` 的符号地址与大小 |
| ★ `disasm-nan-check.sh` | 并排反汇编两个 `wiphy_register` 的 `+0x150..+0x1c0`，字段偏移差异一眼可见 |
| ★ `verify-ops-offsets.sh` | 从 `.ko` 重定位表还原 `cfg80211_ops` 每个槽位指向的函数 |
| ★ `bugtable.py` | 解析 `__bug_table`，把 WARN 的 `brk` 地址映射回 `file:line` |
| ★ `btf-dump.py` | 自写 split-BTF 解析（`--base vmlinux.btf --module xxx.ko`），pahole 打不开设备模块时用 |
| ⚙ `check-testmode-abi.sh` | 用 `nl80211_testmode_do` 等符号判断设备 cfg80211 的构建配置 |
| ⚙ `inspect-device-config.sh` / `cmp-device-config.sh` | 看设备 `/proc/config.gz` 与本地 `.config` 的差异 |
| ⚙ `dump-ops-struct.sh` | 打印 `include/net/cfg80211.h` 里 `struct cfg80211_ops` 的字段与条件编译点 |
| ★ `kcfi-typeid.py` | 读某函数体前 4 字节的 kCFI type id（判断原型是否漂移） |
| ★ `cmp-kcfi-named.py` | **按名字批量对比原厂 vs 自编模块的 kCFI type id**（跨模块原型漂移检查） |
| ★ `kcfi-brute.py` / `kcfi-search.py` | 用同版本 clang 反查某 type id 对应的 C 原型（暴力枚举） |
| ★ `patch-kcfi-uevent.py` | 修 `pld_pcie_uevent` 的 kCFI 漂移（`enum` → `unsigned int`） |
| ⚙ `patch-wondertap-trace.py` | 给 `hdd_wondertap_init` 的 9 个失败出口加行号日志（临时） |
| ⚙ `patch-wt-ctx-trace.py` | 在 passthrough 信道等待前后打 `in_interrupt/preempt/cookie`（临时） |
| ⚙ `grep-qdf-status.sh` / `grep-bh-path.sh` | 查 qdf status 枚举、错误的 errno 映射、BH 关闭点 |

### 6.1 小米分支调研
`scan-xiaomi-branches.sh`（68 个分支的版本 + `kleaf-scripts` 存在性）、
`scan-w-branches.sh`（23 个 `-w-oss` 分支）、
`probe-656x-branches.sh` / `probe-656x-kind.sh`（6.6.57 分支分类）、
`probe-gki.sh` / `probe-gki-2412.sh` / `probe-gki-bisect.sh`（GKI 发布 ↔ sublevel 二分）、
`check-gki-release.sh`、`check-kernel-ver.sh`、`check-miairdrop-pins.sh`、
`inspect-kleafscripts.sh`（确证 `kleaf-scripts` 来自 soc-repo）、
`inspect-socrepo.sh`、`inspect-kernelbuild.sh`（`socrepo_true` 开关）

### 6.2 补丁可行性
`split-xiaomi-patch.sh`（按文件拆分 xiaomi-kernel.patch 并逐个 `git apply --check` → 24 过 / 29 冲突）、
`test-xiaomi-patch.sh`（整体试应用）、
`inspect-conflicts.sh`（看 BUILD.bazel 与 kleaf-scripts 冲突细节）

### 6.3 编译错误定位
`find-smmu-config.sh`、`check-smmu-config.sh`、`find-iommu-guard.sh`、`inspect-iommu-ctx.sh`、
`show-qdfmem-guard.sh`（`IS_ENABLED(CONFIG_ARM_SMMU)` 守卫）、
`find-passthrough-enum.sh`、`check-passthrough-patch.sh`（`WLAN_FEATURE_WONDER_PASSTHROUGH`）、
`find-cnss-wonder-sym.sh`、`inspect-cnss2-wonder.sh`（确认 cnss 符号无实现）、
`inspect-wlan.sh`、`inspect-qcacld-configs.sh`、`inspect-staging.sh`、`inspect-stockabi.sh`

### 6.4 wonder 移植调研
`gauge-wonder-gap.sh`、`check-mac80211-api.sh`、`check-wonder-upstream.sh`、
`show-mac80211-protos.sh`、`show-iftype.sh`、`check-mac80211-on.sh`、
`inspect-wonder-src.sh`、`inspect-wonder-build.sh`、`provenance-check.sh`

### 6.5 其他
`inspect-abk.sh` / `inspect-abk2.sh`（ABK 仓库结构）、
`show-modpost-dump.sh`（modpost 的 5 列格式要求）、
`extract-amss20.sh`、`scan_dex.py`、`scan_dex2.py`（上一阶段固件/APK 分析）

---

## 7. 建议的清理

可安全删除（一次性诊断，结论已写进 `docs/HANDOVER-2026-12-13.md` 与
`docs/kernel-module-build.md`）：

```
assess: inspect-*.sh  check-*.sh  probe-*.sh  scan-*.sh  find-*.sh  gauge-*.sh
        verify-ko-versions.sh  strip-and-inspect-ko.sh  merge-symvers.sh
        gen-stock-symvers.sh  gen-stock-symvers-all.sh  finalize-and-build-wonder.sh
        build-qcacld-legacy.sh  build-qcacld-nomodpostwarn.sh  build-gki-modules.sh
```

保留：`fetch-*`、`hook-qcacld-kconfig.sh`、`add-hwid.sh`、`fix-kernelrelease.sh`、
`gen-symvers-allsystem.sh`、`build-vmlinux-symvers.sh`、`build-mac80211-symvers.sh`、
`make-primary-symvers.sh`、`build-with-stock-abi.sh`、`port-wonder-66.sh`、
`build-wonder.sh`、`patch-wondertap-stub.sh`、`final-verify.sh`、`dev-cleanup.sh`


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
