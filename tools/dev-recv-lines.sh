#!/system/bin/sh
L=/data/local/tmp/airdrop.log
echo "=== receive-side lines"
grep -aE 'acquireReceiveAuthorization|receive AWDL|mDNS advertiser|AirDropBleScanner|BLE scanning|AirDrop receiving|receive AWDL pre-start|mdns bridge: own' $L | tail -40
