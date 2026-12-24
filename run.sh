sw_vers -productVersion
clang -Wno-deprecated-declarations -o v v.c && perl -e "alarm 60; exec @ARGV" ./v; echo "exit $?"
