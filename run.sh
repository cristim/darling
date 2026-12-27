clang -w -fobjc-arc att.m -framework AppKit -o a && ./a
echo "RC $?"
exit 0
