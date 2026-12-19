#!/usr/bin/env bash
cd $HOME/build/madrel || exit 1
unzip -l /mnt/g/airdrop/artifacts/MiAirDrop-2026.12.13.1.zip | head -30
grep -ao 'github.com[^" ]*' $HOME/build/madrel/* 2>/dev/null | head
