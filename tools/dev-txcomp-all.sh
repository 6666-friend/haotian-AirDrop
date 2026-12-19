#!/system/bin/sh
echo "=== TX comp after session start"
dmesg | grep -a 'Wonder TX comp' | tail -25
echo "=== TX comp statuses count"
dmesg | grep -a 'Wonder TX comp' | sed 's/.*status \([0-9]*\).*/status \1/' | sort | uniq -c
echo "=== TX comp lens"
dmesg | grep -a 'Wonder TX comp' | awk '{for(i=1;i<=NF;i++) if($i=="len") l=$(i+1); print l}' | sort -n | uniq -c | tail -15
