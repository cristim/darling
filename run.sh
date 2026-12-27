clang -w appkit-font-find-font-like.m -framework AppKit -framework CoreText -framework CoreFoundation -o a && ./a
echo "RC $?"
clang -w -fobjc-arc w.m -framework CoreText -framework Foundation -o b && ./b
exit 0
