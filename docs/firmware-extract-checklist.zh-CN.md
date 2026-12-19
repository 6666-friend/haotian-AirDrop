# 小米 17/18 系固件包 → 提取 `amss20.bin` 与校验清单（WSL2 离线）

> 目标：从你手上的 17/18 系固件包里拿到 `amss20.bin`（+ 可选 `regdb`），并判断它**能不能给 haotian 用**。
> 全程不需要连接手机。产出 = 一组按机型命名的候选文件 + 一张 `inventory.md` 对照表。
> 相关背景：haotian 原厂固件 `WLAN.GNG.1.0.c2-00047-QCAGNGSWPL_V1.0_V2.0_SILICONZ-1.92400.35.10`，`passthru/wire506/wonder` 字符串均为 0；host driver `5.2.1.119O`。

---

## 0. 判定总原则（先记住这三条，其余都是操作）

1. **硬判据是哈希**：MiAirDrop 已验证可用的 `amss20.bin` = `71fc5c2e…`，`regdb_xiaomi.bin` = `f3806be1…`（在 `blobs/SHA256SUMS`）。你的某个包若撞上 `71fc5c2e…`，直接可用，省掉一整轮试错。
2. **软判据是版本对齐**：候选固件应与 host driver `5.2.1.119O` 同代或略旧。固件比 host 新太多 → WMI 初始化失败（表现为 `insmod` 成功但 `wlan0` 起不来 / `dmesg` fw init timeout）。
3. **字符串只能当参考**：`passthru/wire506` 计数为 0 **不能**证明固件不支持（本机原厂就是 0）；但若**非 0**，是很强的正向信号。

---

## 1. 目录结构与工具（一次性，10 分钟）

```bash
sudo apt update
sudo apt install -y p7zip-full mtools android-sdk-libsparse-utils lz4 unzip file binutils

mkdir -p ~/airdrop-fw/{pkgs,extracted,candidates,tools}
```

`payload-dumper-go`（仅在处理 OTA 包时需要）：从 GitHub Releases 下 `linux-amd64` 单文件，丢进 `~/airdrop-fw/tools/`。

你机器现状：`7z` ✅、`/dev/loop-control` ✅（能 loop mount）；`mtools/simg2img/lz4` 需上面这条 apt 补上。

---

## 2. 先认清包的类型

| 形态 | 特征 | 提取路径 |
|---|---|---|
| fastboot 线刷包 | `.tgz`，里面有 `images/` 目录（`modem.img`、`super.img`、`boot.img`、`flash-all.sh`） | §3 |
| OTA / 卡刷包 | `.zip`，里面有 `payload.bin` + `payload_properties.txt` | §4 |
| 恢复包 | 少见，通常是 `.zip` + `payload.bin` | §4 |

**判断只看一眼**：
```bash
tar -tzf pkg.tgz 2>/dev/null | head        # 有 images/ → fastboot
unzip -l pkg.zip 2>/dev/null | grep payload # 有 payload.bin → OTA
```

> 关键点：WLAN 固件在 **modem 分区**，**不在 `super.img`/`system.img`**。所以"只有 super.img 的包"里找不到 `amss20.bin`。

---

## 3. 从 fastboot 包（.tgz）提取

```bash
cd ~/airdrop-fw
NAME=<机型>__<ROM版本>            # 例：popsicle__OS4.0.x
mkdir -p extracted/$NAME

# 3.1 看清单，确认 modem.img 在哪
tar -tzf pkgs/<包>.tgz | grep -E 'images/(modem|super)' | head

# 3.2 只解 modem.img（别解整包，几十 GB）
tar -xzf pkgs/<包>.tgz -C extracted/$NAME --wildcards 'images/modem.img'

# 3.3 判断是否 sparse
file extracted/$NAME/images/modem.img
#   "Android sparse image" → 需要转换
simg2img extracted/$NAME/images/modem.img extracted/$NAME/modem.raw.img
#   否则直接用 modem.img

# 3.4 展开（三选一，推荐 7z）
IMG=extracted/$NAME/modem.raw.img
7z l "$IMG" | grep -iE 'amss|regdb'          # 先看真实路径与文件名大小写
7z e -y "$IMG" -o"extracted/$NAME/out" '*amss20.bin' '*regdb*.bin'

#   备选：loop mount（需 sudo）
sudo mkdir -p /mnt/modem
sudo mount -o loop,ro "$IMG" /mnt/modem
cp /mnt/modem/image/peach/amss20.bin extracted/$NAME/out/ 2>/dev/null
sudo umount /mnt/modem

#   备选：mtools
mcopy -i "$IMG" '::/image/peach/amss20.bin' extracted/$NAME/out/
```

**vfat 大小写坑**：`7z l` 里可能显示 `IMAGE/PEACH/AMSS20.BIN`，用通配 `'*amss20.bin'` 时注意 `7z` 默认大小写不敏感，但若不通配到就先看清单再精确写。

---

## 4. 从 OTA 包（payload.bin）提取

```bash
cd ~/airdrop-fw
mkdir -p extracted/$NAME
unzip -o pkgs/<包>.zip payload.bin payload_properties.txt -d extracted/$NAME

# 4.1 先列分区，确认 modem 分区的真实名字（modem / modem_a）
../tools/payload-dumper-go -l extracted/$NAME/payload.bin | grep -i modem

# 4.2 只解 modem
../tools/payload-dumper-go -p modem -o extracted/$NAME/out extracted/$NAME/payload.bin
#   若分区名是 modem_a：  -p modem_a

# 4.3 后面同 §3.3 / §3.4（modem.img 同样可能是 sparse 或 vfat）
```

**别解 `super`**：几个 GB，且不含 WLAN 固件。

---

## 5. 每份固件必须记的 6 个字段

| 字段 | 取法 |
|---|---|
| 来源机型 / codename | 包名，或解出 `vendor/build.prop` 看 `ro.product.device` |
| ROM 版本 | 包名里的 `OS4.0.x.y.ZZZCNXM` 之类 |
| 构建日期 | `vendor/build.prop` 的 `ro.build.date`（判断新旧） |
| `amss20.bin` 是否存在 | `ls extracted/$NAME/out/` |
| 大小 + sha256 前 12 位 | `stat -c %s` / `sha256sum` |
| 版本串 | `strings -a amss20.bin \| grep -m3 -E 'WLAN\.GNG'` |

顺带记录分区里还有没有 `regdb_xiaomi.bin` / `regdb.bin`（大小应类似本机 24278）以及 `bdwlan.*`、`phy_ucode*.elf` 的版本（**这些不要换**，见 §7）。

---

## 6. 三层判定（对每份候选打分）

### 第 1 层：哈希对照（决定性）
```bash
sha256sum extracted/*/out/amss20.bin
```
| 结果 | 结论 |
|---|---|
| = `71fc5c2e…` | **已验证可用**（MiAirDrop 在 17PM 上跑通），优先级最高 |
| ≠ 但版本串同系列且构建号相近（如 `1.92xxx.xx`） | 高概率可用，进第 2 层 |
| 版本串跨大版本（如 `1.9xxxx` vs `2.xxxxx`） | 与 host `5.2.1.119O` 的 WMI 兼容性存疑，排后 |

### 第 2 层：版本/时间对齐
- host driver：本机 `5.2.1.119O`；MiAirDrop 目标机 `5.2.1.91G`
- 规则：**host 与 fw 同代或 fw 略旧** 最稳；fw 明显更新 → 大概率 WMI init 失败
- 把每份候选的"构建日期 vs 本机 ROM 日期"记进表里，按接近程度排序

### 第 3 层：字符串（弱信号）
```bash
for f in extracted/*/out/amss20.bin; do
  printf '%s  passthru=%s wire506=%s wonder=%s\n' "$f" \
    "$(grep -a -c passthru "$f")" "$(grep -a -c wire506 "$f")" "$(grep -a -c wonder "$f")"
done
```
非 0 就当加分；全 0 不能排除。

---

## 7. 哪些该换、哪些绝对不能换

| 文件 | 换? | 原因 |
|---|---|---|
| `amss20.bin` | ✅ 换 | 这就是 passthru 能力所在 |
| `regdb_xiaomi.bin` / `regdb.bin` | ⚠️ 两套都试 | 与 amss20 配套；换错可能 5 GHz 法规表异常 |
| `bdwlan.e01..e40` / `bdwlan.elf` | ❌ 不换 | RF 校准，跟机器/射频链绑定 |
| `phy_ucode*.elf` / `Data*.msc` | ❌ 先不换 | 与固件版本耦合，单独换易出怪问题 |
| `WCNSS_qcom_cfg.ini` | ⚠️ 仅按需覆盖单项 | MiAirDrop 只加 `dp_rx_buffer_size=4096`，其余保持原厂 |

---

## 8. 归档命名（方便回滚与复现）

```
~/airdrop-fw/candidates/
  peach__<机型codename>__<ROM版本>__<fw版本串>.amss20.bin
  peach__<机型codename>__<ROM版本>.regdb_xiaomi.bin
  inventory.md
```

`inventory.md` 一行一份，字段见 §5，末尾加一列「状态」：`待测 / 已验证 / 失败(原因)`。

---

## 9. 设备出现时的验证顺序（现在不用做，先记住）

```
1) echo <候选目录> > /sys/module/firmware_class/parameters/path     # 只改路径，不写分区
2) rmmod qca_cld3_peach_v2  →  insmod <patched>.ko
3) dmesg | grep -iE 'fw|WMI|passthru|wlan0'
4) 成功判据：passthru init OK + wonder0 出现 + wlan0 能连
5) 失败回退：echo -n > .../path  →  insmod 原厂 ko
```
每次只换一个变量（先 fw、后 regdb），记录 `dmesg` 与是否掉 Wi-Fi。

---

## 10. 常见坑清单

- `modem.img` 是 **sparse** → 直接 `mount` 会报 `wrong fs type`，先 `simg2img`
- vfat 是 8.3 + LFN：`7z` 里路径可能是全大写
- OTA 的 modem 分区可能叫 `modem_a`；用 `-l` 先确认
- 小米 fastboot 包偶尔不带 `modem.img`（只给 `super.img`）→ 这个包里就没有 WLAN 固件
- 别把 `amss.bin`（非 20 版）和 `amss20.bin` 搞混：本机两个都在，`amss20.bin` 才是 20 版通路
- WSL2 里 loop mount 需要 `sudo`；7z 方案不需要
- 下载的包先 `sha256sum` 存档，避免"同一个包换个名字又拆一遍"

---

## 11. 时间预算

| 步骤 | 时长 |
|---|---|
| 装工具 | 10 min |
| 单个 fastboot 包拆解 | 5–10 min |
| 单个 OTA 包拆解 | 10–20 min（payload 解压慢） |
| 校验 + 记账 | 5 min/份 |

**建议**：先把手上所有 17/18 系包**一次性全拆完、全记账**，再按 §6 排序。这样设备一上线就能按优先级逐个试，不用来回找包。

---

## 附录：判定用到的已知常量

| 常量 | 值 |
|---|---|
| MiAirDrop 已验证 `amss20.bin` sha256 | `71fc5c2eb2df048b6c4b494564cfbef730db879a3d8b4426c31ad23b5d448860` |
| MiAirDrop 已验证 `regdb_xiaomi.bin` sha256 | `f3806be1cf67999b4ed4ecf19b4adfb5d53d8a8f1091d349e86b0952f65e80bb` |
| haotian 原厂 `amss20.bin` sha256 | `90e365a5371c7fb698943e45a0b26e60edbba17d4e9f1e5bf9fdc673538a97fc` |
| haotian 原厂 `regdb_xiaomi.bin` sha256 | `6d6e4dbfa1e657ec26062a9ad594a1e549606451463c120d8c2404b257777bec` |
| haotian 原厂固件版本串 | `WLAN.GNG.1.0.c2-00047-QCAGNGSWPL_V1.0_V2.0_SILICONZ-1.92400.35.10` |
| haotian host driver | `5.2.1.119O`（`qca_cld3_peach_v2`，vermagic `6.6.57-android15-8-4k`） |
| MiAirDrop 目标 host driver | `5.2.1.91G` |
