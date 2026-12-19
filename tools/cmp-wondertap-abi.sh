#!/usr/bin/env bash
# Compare the provider ops prototypes qcacld implements against the ones
# wonder declares.  A mismatch shows up at runtime as a kCFI trap
# ("Internal error: Oops - CFI: ...") on the first indirect call.
A=/home/<user>/build/wlan-popsicle/qcacld-3.0/core/wma/inc/linux/android/wondertap.h
B=/home/<user>/build/wonder-6.6/wondertap_abi.h

extract() {
	sed -n '/^struct wondertap_ops {/,/^};/p' "$1" | grep -E '\(\*[a-z_]+\(' \
		| sed -E 's/^[[:space:]]*//; s/[[:space:]]+/ /g'
}

echo "=== qcacld (what the provider implements)"
extract "$A" | nl
echo
echo "=== wonder (what the consumer calls)"
extract "$B" | nl
echo
echo "=== diff"
diff <(extract "$A") <(extract "$B") && echo "IDENTICAL"
