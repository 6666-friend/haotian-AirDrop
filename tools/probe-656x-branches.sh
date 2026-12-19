#!/usr/bin/env bash
set -u
RAW=https://raw.githubusercontent.com/MiCode/Xiaomi_Kernel_OpenSource

chk() { curl -sS -m 20 -o /dev/null -w '%{http_code}' "$1" 2>/dev/null; }

probe() {
  local b=$1
  echo "=== $b ==="
  mk=$(curl -sS -m 20 "$RAW/$b/Makefile" 2>/dev/null)
  echo "  version: $(printf '%s' "$mk" | awk -F'= *' '/^PATCHLEVEL/{p=$2}/^SUBLEVEL/{s=$2}END{gsub(/ /,"",p);gsub(/ /,"",s);print "6."p"."s}')"
  echo "  kleaf-scripts/android_build.bzl      : $(chk "$RAW/$b/kleaf-scripts/android_build.bzl")"
  echo "  kleaf-scripts/modules_register.bzl   : $(chk "$RAW/$b/kleaf-scripts/modules_register.bzl")"
  echo "  build/msm_kernel_extensions.bzl      : $(chk "$RAW/$b/build/msm_kernel_extensions.bzl")"
  echo "  BUILD.bazel                          : $(chk "$RAW/$b/BUILD.bazel")"
  head=$(curl -sS -m 20 "$RAW/$b/BUILD.bazel" 2>/dev/null | head -12)
  echo "  --- BUILD.bazel head:"
  printf '%s\n' "$head" | sed 's/^/      /'
}

for b in piano-w-oss warsaw-w-oss darwin-w-oss popsicle-w-oss; do probe "$b"; done
