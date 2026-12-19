#!/bin/bash
# Test the hypothesis: the device cfg80211 was built with CONFIG_NL80211_TESTMODE=y,
# which adds testmode_cmd/testmode_dump to struct cfg80211_ops (16 bytes) and
# shifts every later field.  Our build appears to have it off -> ops layout mismatch.
DEV=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
LOC=/home/<user>/build/out-gki/net/wireless/cfg80211.ko
STOCK_QC=/mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko
OUR_QC=/home/<user>/build/ko-out/qca_cld3_peach_v2.ko

for f in "$DEV" "$LOC"; do
    echo "===== $f"
    echo "-- symbols containing testmode:"
    readelf -sW "$f" | grep -i testmode || echo "   (none)"
    echo "-- .rodata strings containing TESTMODE/testmode:"
    strings -a "$f" | grep -i 'testmode' | sort -u | head -20 || true
done

for f in "$STOCK_QC" "$OUR_QC"; do
    echo "===== $f"
    readelf -sW "$f" | grep -i testmode | head -20 || echo "   (no testmode symbols)"
done
