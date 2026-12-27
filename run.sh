clang -w -fobjc-arc one.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
