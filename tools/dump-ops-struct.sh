#!/bin/bash
H=/home/<user>/build/gki-6.6.57/include/net/cfg80211.h
echo "=== struct cfg80211_ops definition in $H"
grep -n 'struct cfg80211_ops {' "$H"
echo "=== guards inside the struct"
awk '/^struct cfg80211_ops \{/,/^\};/' "$H" | grep -n '#if\|#endif\|#else\|#ifdef' 
echo "=== field list with running index"
awk '/^struct cfg80211_ops \{/,/^\};/' "$H" | grep -n '(\*' | head -260
