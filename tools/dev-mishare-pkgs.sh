#!/system/bin/sh
P=com.miui.mishare.connectivity
dumpsys package $P 2>/dev/null | awk '/^  Package \[/{c=8} c-->0{print}' | head -30
