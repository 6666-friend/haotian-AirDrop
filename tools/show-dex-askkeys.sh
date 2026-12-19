#!/usr/bin/env bash
D=/home/<user>/build/mishare-dex
mkdir -p "$D"
cd "$D" || exit 1
[ -f classes.dex ] || unzip -o -q /mnt/g/airdrop/artifacts/mishare-5.5.2.apk 'classes*.dex'
echo "=== dex files"; ls classes*.dex
echo "=== dex keys"
strings -a classes*.dex 2>/dev/null | grep -aE '^TransferID$|^TransferType$|^SenderComputerName$|^SenderIdentityAuthTag$|^FileBomPath$|^FileIsDirectory$|^ShouldConvertMediaFormats$|^ConvertMediaFormats$|^Files$|^Items$|^BundleID$|^SenderModelName$|^FileIcon$|^FileSize$|^FileName$|^FileType$' | sort -u | head -30
echo "=== TransferID occurrences"
strings -a classes*.dex 2>/dev/null | grep -a 'TransferID' | head -10
