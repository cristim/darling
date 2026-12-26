clang -fno-objc-arc -w props.m -framework CoreText -framework Foundation -o t && perl -e "alarm 60; exec @ARGV" ./t 2>&1; echo "RC $?"
exit 0
