swiftc -parse-as-library -swift-version 5 lazy.swift -o lazy 2>&1 | grep error:
perl -e 'alarm 90; exec @ARGV' ./lazy 2>&1 | cut -c1-600; echo "RC ${PIPESTATUS[0]}"
exit 0
