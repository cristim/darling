clang -w appkit-rtf-strikethrough.m -framework AppKit -o a && ./a
echo "RC $?"
clang -w -fobjc-arc w.m -framework AppKit -o b && ./b
exit 0
