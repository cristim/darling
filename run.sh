clang -w cfstring-composed-emoji.c -framework CoreFoundation -o a && ./a; echo "RC a $?"
clang -w coretext-emoji-fallback.m -framework Foundation -framework CoreGraphics -framework CoreText -o b && ./b; echo "RC b $?"
exit 0
