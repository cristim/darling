for t in superscript strikethrough; do clang -w appkit-rtf-$t.m -framework AppKit -o a && ./a
echo "RC $?"; done
exit 0
