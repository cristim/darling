clang -w -fobjc-arc rtf.m -framework AppKit -o b && ./b
echo "RC $?"
exit 0
