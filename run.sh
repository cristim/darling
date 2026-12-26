sw_vers | sed -n 2p
for t in BundleLocTable StringsDictPluralFormat; do clang -fno-objc-arc -Wall $t.m -framework Foundation -o $t && ./$t 2>&1; echo "RC $t $?"; done
