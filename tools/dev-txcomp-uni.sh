#!/system/bin/sh
echo "=== TX comp len 98/118/122"
dmesg | grep -aE 'Wonder TX comp len (98|118|122) ' | tail -20
echo "=== TX comp with status 2"
dmesg | grep -a 'Wonder TX comp' | grep -a 'status 2' | tail -20
echo "=== TX comp lens sorted"
dmesg | grep -a 'Wonder TX comp' | awk '{for(i=1;i<=NF;i++) if($i=="len") l=$(i+1); print l}' | sort -n | uniq -c | head -20
