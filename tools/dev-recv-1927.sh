#!/system/bin/sh
echo "=== receive attempt 00:19:27-00:20:00"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:(19:(2[7-9]|3[0-9]|4[0-9]|5[0-9])|20:0[0-5])' | grep -aE 'MiShare:(Awdl|AirDrop)|XosEngine' | head -40
