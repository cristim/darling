clang -w appkit-textview-vertical-move.m -framework AppKit -o a && perl -e "alarm 60; exec @ARGV" ./a
echo "RC $?"
exit 0
