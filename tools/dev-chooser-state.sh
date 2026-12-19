#!/system/bin/sh
echo "=== top"
dumpsys activity activities 2>/dev/null | grep -m2 -E 'topResumedActivity|ResumedActivity'
echo
echo "=== focus"
dumpsys window 2>/dev/null | grep -m2 -E 'mCurrentFocus|mFocusedApp'
echo
uiautomator dump --compressed /data/local/tmp/ui.xml 2>&1 | tail -2
ls -la /data/local/tmp/ui.xml 2>/dev/null
grep -ao '<node[^>]*>' /data/local/tmp/ui.xml 2>/dev/null | grep -aiE '互传|Apple' | head -8
