clang -w -fobjc-arc undo.m -framework Cocoa -o f && ./f
echo "RC $?"
exit 0
