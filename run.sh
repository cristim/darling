#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; clang++ -std=c++17 -fno-objc-arc -Wall private_stub_utilities.mm -framework Foundation -o private_stub_utilities || exit 1
echo "== apple"; perl -e 'alarm 60; exec @ARGV' ./private_stub_utilities || bad=1
# The same test with our own sources, built here
for f in src/*; do n=$(basename ${f%.*}); mkdir -p own/$n.framework; l="-framework Foundation"; [ $n = SPSupport ] && l="$l -framework AppKit"; c=clang; case $f in *.cpp) c="clang++ -std=c++17";; *.m) c="clang -fno-objc-arc";; esac
	$c -w -I. -fvisibility=hidden -dynamiclib $f $l -o own/$n.framework/$n || bad=1; done
clang++ -std=c++17 -w -fno-objc-arc -DDARLING -DFRAMEWORKS="\"$PWD/own\"" private_stub_utilities.mm -framework Foundation -o private_stub_utilities_own || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV' ./private_stub_utilities_own 2>/dev/null || bad=1
echo "== end"; exit $bad
