#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
bad=0; T=private_photosuifoundation.m; L="-framework AppKit"; clang -fno-objc-arc -w $T $L -o t || exit 1
n=PhotosUIFoundation; p=System/Library/PrivateFrameworks/$n.framework; mkdir -p own/$p
clang -fno-objc-arc -w -I. -fvisibility=hidden -dynamiclib src/$n.m $L -install_name "$PWD/own/$p/$n" -o own/$p/$n || exit 1
clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" $T $L -o t_own || exit 1
uname -m
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || { echo "status $?"; bad=1; }
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || { echo "status $?"; bad=1; }
echo "== end"; exit $bad
