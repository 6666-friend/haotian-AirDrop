#!/usr/bin/env bash
echo "=== proxy env (should be empty in TUN mode) ==="; env | grep -i -E 'proxy' || echo "(none)"
echo
echo "=== connectivity ==="
curl -sS -m 20 -o /dev/null -w 'googlesource: %{http_code}  %{time_total}s  %{speed_download} B/s\n' https://android.googlesource.com/ 2>&1 || echo "googlesource FAIL"
curl -sS -m 20 -o /dev/null -w 'github:       %{http_code}  %{time_total}s\n' https://github.com/ 2>&1 || echo "github FAIL"
echo
echo "=== git ls-remote (the real test) ==="
timeout 60 git ls-remote https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86 HEAD 2>&1 | head -3 || echo "ls-remote FAIL"
echo
echo "=== disk ==="
df -h "$HOME/build" 2>/dev/null | tail -2
echo
echo "=== superproject state ==="
cd "$HOME/build/superproject" 2>/dev/null || { echo "NO superproject"; exit 0; }
git log --oneline -1
git remote -v | head -2
echo "--- .gitmodules"
grep -n -A3 -E 'prebuilts/clang/host/linux-x86|prebuilts/rust' .gitmodules 2>/dev/null | head -30 || echo "(no entries)"
echo "--- on disk"
du -sh prebuilts/clang/host/linux-x86 prebuilts/rust 2>/dev/null || echo "(dirs absent)"
ls -la prebuilts/clang/host/ 2>/dev/null | head -5
