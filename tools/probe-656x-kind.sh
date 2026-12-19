#!/usr/bin/env bash
set -u
RAW=https://raw.githubusercontent.com/MiCode/Xiaomi_Kernel_OpenSource
chk() { curl -sS -m 20 -o /dev/null -w '%{http_code}' "$1" 2>/dev/null; }

printf '%-20s %-9s %-14s %-22s %-20s %s\n' BRANCH VER gki_defconfig vendor_sun-perf vendor_qcom qca_peach
for b in piano-w-oss warsaw-w-oss darwin-w-oss yupei-w-oss annibale-w-oss dada-v-oss; do
  mk=$(curl -sS -m 20 "$RAW/$b/Makefile" 2>/dev/null)
  v=$(printf '%s' "$mk" | awk -F'= *' '/^PATCHLEVEL/{p=$2}/^SUBLEVEL/{s=$2}END{gsub(/ /,"",p);gsub(/ /,"",s);print "6."p"."s}')
  g=$(chk "$RAW/$b/arch/arm64/configs/gki_defconfig")
  vs=$(chk "$RAW/$b/arch/arm64/configs/vendor/sun-perf_defconfig")
  vq=$(chk "$RAW/$b/drivers/soc/qcom/cnss2/main.c")
  qc=$(chk "$RAW/$b/drivers/staging/qcacld-3.0/Kbuild")
  printf '%-20s %-9s %-14s %-22s %-20s %s\n' "$b" "$v" "$g" "$vs" "$vq" "$qc"
done
