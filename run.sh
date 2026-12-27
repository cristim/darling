clang -w -fobjc-arc w.m -framework CoreText -framework Foundation -o b && ./b
echo "RC $?"
exit 0
