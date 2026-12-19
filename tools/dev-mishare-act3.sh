#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== Activity Resolver Table entries (names only)"
dumpsys package $P 2>/dev/null | sed -n '/Activity Resolver Table:/,/Receiver Resolver Table:/p' | grep -aoE 'com\.[A-Za-z0-9_.]+\.[A-Za-z0-9_]+Activity' | sort -u
echo
echo "=== 5.5.2 apk: does the class exist?"
APK=$(pm path $P | head -1 | sed 's/package://')
echo "apk=$APK"
unzip -l "$APK" 2>/dev/null | head -3
echo
echo "=== shared user / disabled components?"
dumpsys package $P 2>/dev/null | grep -aiE 'disabledComponents|enabledComponents|hidden system' | head -5
