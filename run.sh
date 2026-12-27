#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; clang -fno-objc-arc -w private_stub_callhistory.m -framework Foundation -o t || exit 1
echo "== apple"; perl -e 'alarm 60; exec @ARGV' ./t 2>/dev/null || bad=1
for f in src/*.m; do n=$(basename $f .m); p=System/Library/PrivateFrameworks/$n.framework; mkdir -p own/$p; clang -fno-objc-arc -w -I. -fvisibility=hidden -dynamiclib $f -framework Foundation -o own/$p/$n || bad=1; done
clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" private_stub_callhistory.m -framework Foundation -o t_own || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
