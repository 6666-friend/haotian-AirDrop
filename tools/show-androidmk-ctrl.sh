#!/usr/bin/env bash
sed -n '315,340p' $HOME/build/wlan-popsicle/qcacld-3.0/Android.mk
echo "--- Kbuild"
sed -n '5295,5310p' $HOME/build/wlan-popsicle/qcacld-3.0/Kbuild
