clang -w -fobjc-arc mix.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
