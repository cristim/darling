clang -fobjc-arc -framework AppKit baseline.m -o baseline && ./baseline; echo "RC baseline $?"
swiftc -parse-as-library guides.swift -o guides && ./guides; echo "RC guides $?"
