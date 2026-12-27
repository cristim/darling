clang -w -fobjc-arc base.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
