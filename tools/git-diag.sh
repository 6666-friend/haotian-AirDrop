#!/usr/bin/env bash
echo "=== which git ==="; which -a git; git --version; dpkg -S "$(which git)" 2>/dev/null | head -2; snap list 2>/dev/null | grep -i git || echo "(not snap)"
echo "=== git TLS backend ==="; ldd "$(which git)" 2>/dev/null | grep -i -E 'curl|ssl|gnutls|tls'
ldd "$(git --exec-path)/git-remote-https" 2>/dev/null | grep -i -E 'curl|ssl|gnutls'
echo
echo "=== DNS ==="; getent ahosts android.googlesource.com | head -6
echo
echo "=== curl v4 vs v6 ==="
curl -4 -sS -m 20 -o /dev/null -w 'v4: %{http_code} %{time_total}s\n' https://android.googlesource.com/ 2>&1 || echo "v4 FAIL"
curl -6 -sS -m 20 -o /dev/null -w 'v6: %{http_code} %{time_total}s\n' https://android.googlesource.com/ 2>&1 || echo "v6 FAIL"
curl -sS --http2 -m 20 -o /dev/null -w 'h2: %{http_code} %{time_total}s\n' https://android.googlesource.com/ 2>&1 || echo "h2 FAIL"
echo
echo "=== git to github (control) ==="
timeout 45 git ls-remote https://github.com/git/git HEAD 2>&1 | head -2 || echo "github ls-remote FAIL"
echo
echo "=== git to googlesource, forced h1.1 ==="
timeout 45 git -c http.version=HTTP/1.1 ls-remote https://android.googlesource.com/platform/prebuilts/rust HEAD 2>&1 | head -3 || echo "FAIL h1.1"
echo
echo "=== git trace tail ==="
GIT_TRACE_CURL=1 timeout 45 git ls-remote https://android.googlesource.com/platform/prebuilts/rust HEAD 2>&1 | tail -25
echo
echo "=== MTU ==="
ip link show | grep -E '^[0-9]+:' | head -5
cat /sys/class/net/$(ip route | awk '/^default/{print $5; exit}')/mtu 2>/dev/null
echo "=== mtu clamp test (1450 payload) ==="
ping -c1 -W2 -M do -s 1450 android.googlesource.com 2>&1 | tail -3
ping -c1 -W2 -M do -s 1200 android.googlesource.com 2>&1 | tail -3
