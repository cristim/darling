clang -w -fobjc-arc ctx.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
