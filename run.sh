#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0
clang -w private_stub_views.m -framework AppKit -framework CoreGraphics -o mac || bad=1
clang -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" private_stub_views.m -framework Foundation -o catalyst || bad=1
for t in mac catalyst; do echo "== $t"; perl -e 'alarm 60; exec @ARGV' ./$t || bad=1; done
exit $bad
