#!/usr/bin/env bash
cd /home/<user>/build || exit 1
rm -rf /tmp/dex && mkdir -p /tmp/dex
cd /tmp/dex
unzip -o -q /mnt/g/airdrop/artifacts/mishare-5.5.2.apk 'classes*.dex' 2>/dev/null
ls -la classes*.dex 2>/dev/null | head
strings -a classes*.dex 2>/dev/null | grep -aE 'SenderComputerName|SenderModelName|SenderID|FileIcon|FileLength|FileType|FileStyle|ReceiverMediaCapabilities|AskResponse|Ask\b|Discover' | sort -u | head -40
