#!/system/bin/sh
# print a quick summary of everything AirDrop-related recorded so far
L=/data/local/tmp/airdrop4.log
echo "=== file: $L  lines=$(wc -l < $L)"
echo "--- mDNS / receive / pkt"
grep -aE 'mdns bridge|mDNS|pkt (tx|rx)|AirDropClient|Discover|receive|Receive' $L | tail -30
