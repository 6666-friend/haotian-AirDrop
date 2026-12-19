#!/system/bin/sh
echo "=== firmware dirs for wlan ==="
for d in /vendor/firmware /vendor/firmware_mnt/image /odm/firmware /apex/com.xiaomi.wifi/etc /etc/firmware; do
  [ -d "$d/wlan/qca_cld" ] && { echo "--- $d/wlan/qca_cld"; ls "$d/wlan/qca_cld" 2>/dev/null | head -10; }
done
echo
echo "=== find WCNSS_qcom_cfg.ini ==="
find /vendor /odm /apex/com.xiaomi.wifi -name 'WCNSS_qcom_cfg.ini' 2>/dev/null | head -5
echo
echo "=== boot-time firmware request for the STOCK driver (from dmesg) ==="
dmesg | grep -i 'firmware: loading.*wlan' | head -10
echo
echo "=== our driver's request ==="
dmesg | grep -i 'firmware: loading.*wlan' | tail -3
echo
echo "=== head of the WARN at hdd_cfg80211_wiphy_alloc ==="
dmesg | grep -n -B5 'hdd_cfg80211_wiphy_alloc+0x3c' | head -30
