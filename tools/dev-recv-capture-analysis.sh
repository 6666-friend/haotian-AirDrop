#!/system/bin/sh
L=/data/local/tmp/airdrop4.log
echo "=== lines: $(wc -l < $L)  last: $(tail -1 $L | cut -c1-40)"
echo
echo "=== receive-side session?"
grep -aE 'acquireReceiveAuthorization|AirDrop receiving|receive AWDL pre-start|mDNS advertiser created|BLE scanning started|mdns bridge: own' $L | tail -20
echo
echo "=== pkt / Discover / client"
grep -aE 'pkt (tx|rx)|Discover probe|AirDropClient created|add peer|SET_STATION_INFO' $L | tail -30
