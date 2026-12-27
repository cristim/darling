clang -w -fobjc-arc ask.m -framework AppKit -o a && ./a
echo "RC $?"
exit 0
