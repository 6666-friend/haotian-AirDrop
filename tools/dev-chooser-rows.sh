#!/system/bin/sh
echo "=== chooser entries at 00:06:37-44"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:(3[5-9]|4[0-5])' | grep -aiE 'Add DisplayResolveInfo|ResolverListAdapter|startSelected|MiuiChooserGridAdapter: ' | head -30
