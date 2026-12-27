clang -w -fobjc-arc fix.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
