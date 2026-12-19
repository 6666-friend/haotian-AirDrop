#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:09:5(8\.[5-9]|9\.[0-2])' | grep -aiE 'Resolver|Chooser|select|click|trampoline|sharop|AirDrop' | head -30
