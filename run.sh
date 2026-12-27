clang -w -fobjc-arc should.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
