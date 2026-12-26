sw_vers | sed -n 2p
swiftc -parse-as-library -swift-version 5 lazy.swift -o lazy 2>&1 | grep error:
for k in $1; do perl -e 'alarm 40; exec @ARGV' ./lazy $k 2>&1 | cut -c1-900; echo "RC $k ${PIPESTATUS[0]}"; done
exit 0
