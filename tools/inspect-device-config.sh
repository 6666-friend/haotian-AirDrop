#!/bin/bash
DEVCFG=/mnt/g/airdrop/artifacts/device/config.gz
zcat "$DEVCFG" > /tmp/dev.config 2>/dev/null || cp "$DEVCFG" /tmp/dev.config
echo "lines: $(wc -l < /tmp/dev.config)"
echo "--- any NL80211 / CFG80211 lines:"
grep -n 'NL80211\|CFG80211' /tmp/dev.config | head -40
echo "--- first 5 lines:"
head -5 /tmp/dev.config
echo "--- last 5 lines:"
tail -5 /tmp/dev.config
