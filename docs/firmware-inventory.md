# 固件清单（从 OTA 包解出的 WLAN 固件）

> 来源：`G:\airdrop\Payload Dumper\Payload Dumper\`（4 个已解包 OTA）
> 提取：WSL + `7z x -r`（按完整路径解，避免 `peach/` 与 `kiwi/` 同名覆盖）
> 归档：`G:\airdrop\candidates\`

---

## 1. 机型与芯片归属（已核实）

| 包 | codename | 机型 | WLAN 固件目录 | 芯片族 | 对 haotian 有用? |
|---|---|---|---|---|---|
| `OS4.0.36.0.XEOCNXM` | **madrid** | **小米 18 Pro Max** | `image/fig/` | **CNG**（WCN7750） | ❌ 芯片不同 |
| `OS4.0.6.0.XEQCNXM` | **venice** | 小米 18 | `image/fig/` + `image/wcn7750/` | **CNG** | ❌ |
| `OS4.0.36.0.XFRCNXM` | hongkong | 未知（同代） | `image/fig/` + `image/wcn7750/` | **CNG** | ❌ |
| `OS4.0.10.0.XPBCNXM` | **popsicle** | 小米 17 Pro Max | `image/peach/` + `image/kiwi/` | **GNG**（peach）/ HMT（kiwi） | ⚠️ 同族，可作对照 |
| — | haotian | 小米 15 Pro（本机） | `image/peach/` | **GNG** | ✅ 基线 |
| — | SM-S9xx | Galaxy S26 Ultra（MiAirDrop） | `peach/` | **GNG** | ✅ 已知可用（待下载） |

`madrid` 与官网包名逐字节一致：`madrid-ota_full-OS4.0.36.0.XEOCNXM-user-17.0-b5a7b1ef20.zip`（MD5 `b5a7b1ef20…`），型号页明确写 **Xiaomi 18 Pro Max**。

### 结论：18 系换了 WLAN 芯片

```
小米 18 / 18 Pro Max / hongkong : image/fig/ + image/wcn7750/   →  WLAN.CNG.1.0-02416-...
小米 17 Pro Max (popsicle)      : image/peach/ + image/kiwi/    →  WLAN.GNG.2.0-01294.3-...
小米 15 Pro (haotian, 本机)      : image/peach/                  →  WLAN.GNG.1.0.c2-00047-...
```

**18 系的 `amss20.bin` 不能用在 haotian 上**（CNG ≠ GNG，芯片与固件都不兼容）。
这推翻了我上一版"18 系是首选固件来源"的判断——18 系的价值不在固件，在**系统镜像里的实现**（见 §5）。

---

## 2. `amss20.bin` 候选（只列 GNG 族有意义的）

| 来源 | 版本串 | 大小 | sha256（前 16） | 判定 |
|---|---|---|---|---|
| haotian 原厂 | `GNG.1.0.c2-00047` / `1.92400.35.10` | 6,930,496 | `90e365a5371c7fb6` | 基线，无 passthru 证据 |
| popsicle（17PM） | `GNG.2.0-01294.3` / `1.121647.68` | 7,319,616 | `8d0ac09be5489393` | 待测；主版本跳了一代 |
| S26U（MiAirDrop） | — | — | `71fc5c2eb2df048b` | ⏳ **唯一实证可用，待下载** |

> 另外两族仅供排除：`CNG`（madrid/venice/hongkong，8,679,664 / 8,696,048），`HMT`（popsicle 的 kiwi，6,414,400）。

### passthru 字符串检查（此判据无效）

| 文件 | `passthru` | `wire506` | `wonder` | `awdl` |
|---|---|---|---|---|
| haotian 原厂 | 0 | 0 | 0 | 0 |
| popsicle peach | 0 | 0 | 0 | 0 |
| madrid fig | 0 | 0 | 0 | 0 |

全 0，包括已知可用的那类 → 只能靠实际加载后 WMI 是否接受命令来判定。

---

## 3. `regdb` 对照

| 来源 | `regdb.bin` | `regdb_xiaomi.bin` |
|---|---|---|
| haotian 原厂 | `fb27c41cc597da66` | `6d6e4dbfa1e657ec` |
| **popsicle peach** | **`f3806be1cf67999b`** ← 与 MiAirDrop 的"已验证 regdb"完全一致 | `4145c2920063eea3` |
| madrid fig | `3029c18b47a96b49` | `3d0b31747b0aafc0` |
| venice fig | `3029c18b47a96b49` | `4be249c32a7e529c` |

MiAirDrop 文档里的 `regdb_xiaomi.bin` 实际对应小米包里的 `peach/regdb.bin`。
→ 我们已持有与它验证环境相同的 regdb，配对测试无需再等。

---

## 4. 归档文件（`G:\airdrop\candidates\`）

```
popsicle-...__peach__amss20.bin     7,319,616   ← GNG 对照候选
popsicle-...__peach__regdb.bin         24,278   ← 已知可用 regdb
madrid-...__fig__amss20.bin         8,679,664   （CNG，排除）
venice-...__fig__amss20.bin         8,696,048   （CNG，排除）
hongkong-...__fig__amss20.bin       8,679,664   （CNG，排除）
popsicle-...__kiwi__amss20.bin      6,414,400   （HMT，排除）
```

---

## 5. 18 系 ROM 的真正价值：不是固件，是实现

既然 18 系（唯一原生带 AirDrop 的一代）用的是 **CNG/WCN7750**，它的 `vendor` / `vendor_dlkm` 里会有：

| 目标文件 | 位置（推测） | 为什么重要 |
|---|---|---|
| `wonder.ko` | `/vendor_dlkm/lib/modules/` | 真实的 Wonder consumer，能确认 sysctl/接口/参数，且可对照 6.6 移植 |
| `qca_cld3_wcn7750.ko` | 同上 | **带 Wonder provider 的已编译驱动**：`modinfo` 的参数名、`strings` 里的函数名/日志，直接告诉我们 provider 要暴露什么 |
| 真实 XOS 服务 | `/system/bin/`、`/vendor/bin/`、`/system_ext` | 它是 native 还是 Java？**是否由它自己注册 NetworkAgent**（直接回答 C3） |
| `MIshare` 系统版 | `/system/app` 或 `/product` | 与 17 系/本机的 5.5.0 比较，看权限与签名差异 |

→ **建议从 18 系 OTA 里再多解两个分区：`vendor_dlkm` 和 `system`（或 `vendor`）**。
   用同一个 Payload Dumper 选分区即可，不需要重新下载。

---

## 6. 三星固件实测（2026-12-12）

拿到的三星包：`CP_S9480ZCS6AZK1_CP37245363_..._MULTI_CERT.tar.md5`（Galaxy S26 Ultra 国行，102 MB）。

```
tar -xf  →  modem.bin.lz4 (98 MB)
lz4 -d   →  modem.bin (190 MB, FAT16, 209 文件, fsck 干净；lz4 报校验错误但数据完整)
内容     →  image/S702/、image/kaanapali/（SM8850）、image/modem.b00..b10、ipa_fws
```

**没有 `image/peach/`，也没有任何 `amss/bdwlan/regdb/wlan` 文件** → 这个 CP 只含 modem DSP 固件。
（详见 [`samsung-firmware-unpack.md`](samsung-firmware-unpack.md) §8）

### 替代来源建议

| 优先级 | 来源 | 理由 |
|---|---|---|
| ★★★ | **Galaxy S24 Ultra `SM-S928B` 的 CP（`S928BXXU6EZIF`）** | houji 项目实证：其 modem 分区里有 `amss20.bin`，他们就是用它跑通的 |
| ★★ | S26U 的 **AP**（取 `vendor.img` → `/vendor/firmware/peach/`） | 体积大，但三星较新机型可能把 WLAN FW 放在 vendor |
| ★ | S26U 其他区域 CP（美版/欧版） | 不确定，先看有没有 `image/peach/` |

---

## 7. 下一步

1. **换成 S24U `SM-S928B` 的 CP（EZIF）**——目前最有把握的 GNG 固件来源。
2. **从 18 系 OTA 补解 `vendor_dlkm` + `vendor`/`system`**（hongkong 已解，见 `docs/xiaomi18-artifacts-findings.md`）。
3. 固件测试顺序（等驱动能加载）：
   - ① haotian 原厂（成本 0，先排除）
   - ② popsicle `GNG 2.0`（同族，验证版本边界）
   - ③ S24U EZIF / S26U（跨 OEM，已知可用系）
4. 每次都只换 `amss20.bin`，`regdb` 先用 `f3806be1`，再试原厂 `6d6e4dbf`。
