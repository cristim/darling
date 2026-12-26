sw_vers | sed -n 2p
clang -fno-objc-arc -Wall coretext-font-book-names.m -framework CoreText -framework CoreGraphics -framework Foundation -o t && perl -e "alarm 60; exec @ARGV" ./t; echo "RC $?"
exit 0
