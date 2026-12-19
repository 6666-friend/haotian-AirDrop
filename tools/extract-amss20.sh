#!/usr/bin/env bash
# extract-amss20.sh — 从小米 fastboot/OTA 固件包里提取 WLAN 固件（amss20.bin / regdb），
# 并生成可对照的 inventory 记录。只在本地写文件，不接触手机、不写任何分区。
#
# 用法:
#   ./extract-amss20.sh <固件包> [输出根目录]
# 例:
#   ./extract-amss20.sh ~/airdrop-fw/pkgs/popsicle_OS4.0.8.0.tgz
#   ./extract-amss20.sh ~/airdrop-fw/pkgs/popsicle_ota.zip ~/airdrop-fw
#
# 依赖: p7zip-full, android-sdk-libsparse-utils(simg2img), file, binutils(strings)
#      OTA 包还需要 payload-dumper-go（放 PATH 或 ~/airdrop-fw/tools/）
set -euo pipefail

PKG="${1:-}"
OUT_ROOT="${2:-$HOME/airdrop-fw}"

if [[ -z "$PKG" || ! -f "$PKG" ]]; then
  echo "用法: $0 <固件包.tgz|.zip> [输出根目录]" >&2
  exit 2
fi

PKG="$(readlink -f "$PKG")"
NAME="$(basename "${PKG%.*}")"
NAME="${NAME%%.tar}"
WORK="$OUT_ROOT/extracted/$NAME"
DEST="$OUT_ROOT/candidates"
INV="$OUT_ROOT/inventory.md"
mkdir -p "$WORK" "$DEST" "$OUT_ROOT/tools"

log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

need() { command -v "$1" >/dev/null 2>&1 || die "缺少 $1（$2）"; }
need 7z "sudo apt install p7zip-full"
have_strings=1; command -v strings >/dev/null 2>&1 || have_strings=0

# ---------- 1. 取出 modem 分区镜像 ----------
MODEM=""
case "$PKG" in
  *.tgz|*.tar.gz|*.tar)
    log "识别为 fastboot 包，查找 images/modem.img"
    tar -tzf "$PKG" | grep -qE 'images/modem\.img$' \
      || die "包里没有 images/modem.img（可能只给了 super.img，那里面不含 WLAN 固件）"
    tar -xzf "$PKG" -C "$WORK" --wildcards 'images/modem.img'
    MODEM="$WORK/images/modem.img"
    ;;
  *.zip)
    if unzip -l "$PKG" | grep -q 'payload\.bin'; then
      log "识别为 OTA 包（payload.bin）"
      unzip -o -q "$PKG" payload.bin payload_properties.txt -d "$WORK" || true
      DUMPER="$(command -v payload-dumper-go || true)"
      [[ -z "$DUMPER" && -x "$OUT_ROOT/tools/payload-dumper-go" ]] && DUMPER="$OUT_ROOT/tools/payload-dumper-go"
      [[ -n "$DUMPER" ]] || die "需要 payload-dumper-go（放 PATH 或 $OUT_ROOT/tools/）"
      PART="$("$DUMPER" -l "$WORK/payload.bin" | grep -oE 'modem(_[ab])?' | head -1 || true)"
      [[ -n "$PART" ]] || die "payload 里没找到 modem 分区"
      log "payload 中的分区名: $PART"
      "$DUMPER" -p "$PART" -o "$WORK/payload-out" "$WORK/payload.bin"
      MODEM="$(find "$WORK/payload-out" -name 'modem*.img' | head -1)"
      [[ -n "$MODEM" ]] || die "payload 解出的 modem 镜像找不到"
    else
      # 有些"卡刷包"里直接就是 images/modem.img
      unzip -l "$PKG" | grep -qE 'images/modem\.img' || die "zip 里既无 payload.bin 也无 images/modem.img"
      log "识别为含 images/ 的 zip 包"
      unzip -o -q "$PKG" 'images/modem.img' -d "$WORK"
      MODEM="$WORK/images/modem.img"
    fi
    ;;
  *) die "不认识的扩展名: $PKG" ;;
esac

# ---------- 2. sparse 转换 ----------
if command -v file >/dev/null 2>&1 && file "$MODEM" | grep -qi 'Android sparse'; then
  need simg2img "sudo apt install android-sdk-libsparse-utils"
  log "modem.img 是 sparse，转换中…"
  simg2img "$MODEM" "$WORK/modem.raw.img"
  MODEM="$WORK/modem.raw.img"
fi

# ---------- 3. 展开 vfat 并取出目标文件 ----------
log "modem 镜像: $MODEM"
7z l "$MODEM" | grep -iE 'amss|regdb' | sed 's/^/    /' || true

mkdir -p "$WORK/out"
7z e -y -o"$WORK/out" "$MODEM" '*amss20.bin' '*regdb*.bin' >/dev/null || \
  die "7z 未能取出 amss20.bin（先看上面的清单确认路径/文件名）"

AMSS="$WORK/out/amss20.bin"
[[ -f "$AMSS" ]] || die "没找到 amss20.bin（本包可能不含该文件）"

# ---------- 4. 统计与记账 ----------
FW_VER="n/a"
if [[ $have_strings -eq 1 ]]; then
  FW_VER="$(strings -a "$AMSS" | grep -m1 -E 'WLAN\.GNG' || echo n/a)"
fi
SIZE="$(stat -c %s "$AMSS")"
SHA="$(sha256sum "$AMSS" | cut -d' ' -f1)"
KNOWN="71fc5c2eb2df048b6c4b494564cfbef730db879a3d8b4426c31ad23b5d448860"
if [[ "$SHA" == "$KNOWN" ]]; then VERDICT="✅ 与 MiAirDrop 已验证版本一致"; else VERDICT="待测"; fi

SAFE_VER="$(printf '%s' "$FW_VER" | tr -c 'A-Za-z0-9._-' '_' | cut -c1-60)"
cp -f "$AMSS" "$DEST/peach__${NAME}__${SAFE_VER}.amss20.bin"
for r in "$WORK"/out/regdb*.bin; do
  [[ -f "$r" ]] && cp -f "$r" "$DEST/peach__${NAME}__$(basename "$r")"
done

PASSTHRU="n/a"
if [[ $have_strings -eq 1 ]]; then
  PASSTHRU="passthru=$(grep -a -c passthru "$AMSS" || true) wire506=$(grep -a -c wire506 "$AMSS" || true) wonder=$(grep -a -c wonder "$AMSS" || true)"
fi

{
  echo "| $(date +%F) | $NAME | $SIZE | ${SHA:0:12} | $FW_VER | $PASSTHRU | $VERDICT |"
} >> "$INV"
if [[ ! -s "$INV" ]] || [[ "$(grep -c '^| 日期' "$INV" 2>/dev/null || echo 0)" == "0" ]]; then
  { echo "| 日期 | 来源包 | 大小 | sha256(12) | 固件版本串 | 字符串计数 | 结论 |"
    echo "|---|---|---|---|---|---|---|"; } > "$INV.tmp"
  grep -v '^| 日期\|^|---' "$INV" >> "$INV.tmp" 2>/dev/null || true
  mv -f "$INV.tmp" "$INV"
fi

cat <<EOF

================ 提取完成 ================
包            : $NAME
amss20.bin    : $DEST/peach__${NAME}__${SAFE_VER}.amss20.bin
大小          : $SIZE bytes
sha256        : $SHA
固件版本串    : $FW_VER
字符串计数    : $PASSTHRU   (0 不能证明不支持，仅作参考)
结论          : $VERDICT
inventory     : $INV
==========================================
EOF
