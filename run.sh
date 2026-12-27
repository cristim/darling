#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; L="-framework AppKit -framework QuartzCore -framework CoreGraphics -framework Foundation"; N=AMPDesktopUI; p=System/Library/PrivateFrameworks/$N.framework; mkdir -p own/$p
clang -fno-objc-arc -w private_stub_ampdesktopui.m $L -o t & clang -fno-objc-arc -w act.m $L -o act &
{ clang -fno-objc-arc -w -I. -fvisibility=hidden -dynamiclib src/$N.m $L -o own/$p/$N; clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" private_stub_ampdesktopui.m $L -o t_own; } & wait
for x in t t_own act own/$p/$N; do [ -e $x ] || { echo "not built: $x"; exit 1; }; done
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || { echo "status $?"; bad=1; }
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || { echo "status $?"; bad=1; }
echo "== actions"; perl -e 'alarm 20; exec @ARGV or exit 127' ./act 2>/dev/null || echo "status $?"
echo "== end"; exit $bad
