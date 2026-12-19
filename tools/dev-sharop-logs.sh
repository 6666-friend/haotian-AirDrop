#!/system/bin/sh
echo "=== all 'sharop' lines 00:06:35-00:07:00"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:0[67]' | grep -ai 'sharop' | head -30
echo
echo "=== chooser finish lines near the tap"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:(3[89]|4[0-9])' | grep -aiE 'chooser.*(finish|result)|ChooserActivity.*(finish|start)|UriGrants|grant' | head -20
echo
echo "=== TransActivity source logs (MiShare?)"
logcat -d -b all 2>/dev/null | grep -ai 'TransActivity' | grep -aiE 'MiShare|finish|airdrop' | tail -15
