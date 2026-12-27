clang -w appkit-rtf-superscript.m -framework AppKit -o a && ./a
echo "RC $?"
clang -w -fobjc-arc rtf.m -framework AppKit -o b && ./b
echo "RC $?"
exit 0
