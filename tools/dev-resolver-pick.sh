#!/system/bin/sh
echo "=== 00:09:55-58.96 resolver/click events"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:09:5[5-8]' | grep -aiE 'ResolverActivity|ResolverListAdapter|ChooserActivity|startSelected|click|MIUIInput|uiautomator|Accessibility' | head -30
