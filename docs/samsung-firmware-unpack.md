# 三星线刷包（Odin 固件）解包指南

> 目标：从三星官方固件里取出 `image/peach/amss20.bin`（+ `regdb_xiaomi.bin`）。
> 只需下载 **CP 文件**（约 100–300 MB），不必下 10 GB 全量包。

---

## 1. 三星固件包的结构

从 SamFW / Frija / SamMobile 下载到的通常是：

```
SM-S9xx_..._firmware.zip
├── AP_<型号>_....tar.md5      # system / vendor / boot
├── BL_<型号>_....tar.md5      # bootloader
├── CP_<型号>_....tar.md5      # ★ modem（WLAN 固件在这里）
├── CSC_<型号>_....tar.md5     # 区域配置
└── HOME_CSC_<型号>_....tar.md5
```

**WLAN 固件（`amss20.bin` / `regdb*.bin`）只在 `CP` 里**，而且 `CP` 可以单独下载。
部分站点把 CP 单独打包成 `CP_xxx.zip`，先解压得到 `.tar.md5`。

---

## 2. 解包（WSL / Linux）

```bash
mkdir -p ~/samsung && cd ~/samsung

# 1) 解 tar.md5（文件尾部附加的 md5 会让 tar 提示 "trailing garbage ignored"，正常）
tar -xf CP_*.tar.md5
ls -lh
# 常见结果： NON-HLOS.bin   modem.bin   modem_debug.bin
```

`NON-HLOS.bin` 就是 modem 分区镜像（FAT16/vfat），里面有 `image/peach/...`。

```bash
# 2) 确认类型
file NON-HLOS.bin
#   期望： DOS/MBR boot sector ... FAT (16 bit)
#   若显示 "Android sparse image" → 先 simg2img NON-HLOS.bin NON-HLOS.raw

# 3) 列内容，确认有 peach 目录
7z l NON-HLOS.bin | grep -iE 'peach|amss|regdb' | head -20

# 4) 按完整路径提取（避免同名覆盖）
7z x -y -o out NON-HLOS.bin 'image/peach/amss20.bin' 'image/peach/regdb*.bin'
ls -l out/image/peach/
```

> ⚠️ 不要用 `7z e`（平铺）：一个包里可能同时有 `image/peach/`、`image/fig/`、`image/kiwi/`，
> 同名文件会互相覆盖（我们在小米包上就踩过）。

---

## 3. 校验（关键）

```bash
sha256sum out/image/peach/amss20.bin
# 期望 71fc5c2eb2df048b6c4b494564cfbef730db879a3d8b4426c31ad23b5d448860  ← MiAirDrop 已验证
strings -a out/image/peach/amss20.bin | grep -m2 'WLAN\.GNG'

sha256sum out/image/peach/regdb_xiaomi.bin out/image/peach/regdb.bin
# 期望其中之一 = f3806be1cf67999b4ed4ecf19b4adfb5d53d8a8f1091d349e86b0952f65e80bb
```

- **撞上 `71fc5c2e…` → 直接锁定**，这就是 MiAirDrop 在 17 Pro Max 上跑通的那份。
- 哈希不同但版本串是 `WLAN.GNG…` → 仍是候选，按 §5 排序。
- 版本串是 `WLAN.CNG…` / `WLAN.HMT…` → 芯片族不对（那是 WCN7750 / WCN6856），**直接用不了**。

---

## 4. 只有 `.tar` 没有 md5？

一样处理：`tar -xf CP_xxx.tar`。
若遇到 `.lz4`（少见，三星部分 boot 分区会用）：
```bash
sudo apt install lz4
unlz4 CP_xxx.tar.lz4
```

---

## 5. 候选优先级（当前认知）

| 来源 | 芯片族 | 版本串 | 判定 |
|---|---|---|---|
| Galaxy S26 Ultra（MiAirDrop 用） | GNG | — | ★ 已知可用（`71fc5c2e`） |
| 小米 17 Pro Max `peach` | GNG | `GNG.2.0-01294.3` | 同族对照 |
| 小米 15 Pro（本机原厂） | GNG | `GNG.1.0.c2-00047` | 基线 |
| 小米 18 系（madrid/venice/hongkong） | **CNG** | `CNG.1.0-02416` | ❌ 芯片不同 |

> 判断只看两件事：**芯片族（GNG/CNG/HMT）+ 版本段**。字符串里的 `passthru/wire506` 全是 0，没有参考价值。

---

## 6. 常见坑

| 现象 | 原因 | 处理 |
|---|---|---|
| `tar: 忽略了尾部垃圾` | 文件名里的 `.md5` 是附加校验 | 正常，忽略 |
| `7z l` 里路径是大写 | vfat 8.3 + LFN | 通配时注意，或先看清单 |
| 解出来没有 `peach/` | 该 CP 属于别的芯片批次 | 换区域或换型号的 CP |
| `file` 显示 sparse | 分区是 sparse 镜像 | `simg2img` 后再说 |
| 只想验证哈希 | 不必解整个镜像 | `7z e` 单个文件即可 |

---

## 7. 一条命令版（放到 `~/samsung` 里跑）

```bash
tar -xf CP_*.tar.md5 && \
mkdir -p out && \
7z x -y -o out NON-HLOS.bin 'image/peach/amss20.bin' 'image/peach/regdb*.bin' && \
sha256sum out/image/peach/*.bin && \
strings -a out/image/peach/amss20.bin | grep -m1 'WLAN\.'
```

---

## 8. 实测记录：S26U 国行 CP 里**没有** WLAN 固件

已实测 `CP_S9480ZCS6AZK1_..._MULTI_CERT.tar.md5`（Galaxy S26 Ultra，国行，102 MB）：

```
tar -xf  →  modem.bin.lz4  (98 MB)
lz4 -d   →  modem.bin      (190 MB, FAT16, 209 个文件, fsck 干净)
```

镜像里只有 **modem DSP 固件**，没有 `peach/`：

```
image/S702/s702_firmware.bin      (2.1 MB)
image/kaanapali/qdsp6m.qdb        (7.4 MB)     ← SM8850 SoC 代号
image/modem.b00 … modem.b10
image/ipa_fws*
verinfo/ver_info.txt
```

全盘搜 `amss / bdwlan / regdb / wlan` → **0 命中**。

### 结论与替代方案

| 方案 | 代价 | 把握 |
|---|---|---|
| **Galaxy S24 Ultra `SM-S928B` 的 CP（`S928BXXU6EZIF`）** | ~100–200 MB | ★★★ houji 项目实证：其 modem 分区里有 `amss20.bin`（他们就是用它跑通的） |
| S26U 的 **AP** 文件（取 `vendor.img` → `/vendor/firmware/peach/`） | 8–10 GB | ★★ 可能；三星较新机型把 WLAN FW 挪到 vendor |
| S26U **其他区域**的 CP（美版/欧版） | ~100–300 MB | ★ 不确定，值得先看有没有 `peach/` |
| 小米 17 Pro Max 的 `peach`（我们已有 GNG 2.0） | 已有 | ★ 同族但大概率无 passthru |

**判断顺序**：解开 CP 后先 `7z l` 看有没有 `image/peach/`；没有就立刻换型号/区域，别浪费时间。

### 另一个坑：`modem.bin.lz4` 的解压

- 三星用 LZ4 帧压缩，需要 `sudo apt install lz4`。
- 实测本包 `lz4 -d` 会报 `ERROR_contentChecksum_invalid`，但**数据是完整的**：
  解出 199,233,005 字节，截到 4096 对齐后 `fsck.fat` 检查为干净 FAT16。
- 所以遇到它别慌：先 `lz4 -d`（忽略报错），再用 `file` + `fsck.vfat -n` 确认镜像完整。

