clang -w -fobjc-arc lines.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
