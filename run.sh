sw_vers | sed -n 2p
for t in coretext-font-book-names coretext-font-compare owner; do
clang -fno-objc-arc -Wall $t.m -framework CoreText -framework CoreGraphics -framework Foundation -o $t && perl -e "alarm 60; exec @ARGV" ./$t; echo "RC $t $?"
done
exit 0
