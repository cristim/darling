#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
SDK=$(xcrun --show-sdk-path)
clang -fobjc-arc -w kinds.m -framework Foundation -framework AppKit -o kinds || exit 1
clang -fobjc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$SDK" -iframework "$SDK/System/iOSSupport/System/Library/Frameworks" kinds.m -framework Foundation -framework UIKit -o kinds-catalyst || exit 1
limit() { perl -e 'alarm shift; exec @ARGV' "$@" < /dev/null 2>&1; }
for l in AOSUI CharacterPicker IntentsCore ContactsAutocompleteUI LoginUIKit PassKitCore; do echo "== $l"; limit 20 ./kinds $l "" | cut -c1-300; echo "status ${PIPESTATUS[0]}"; done
for l in CallsSearch TeaSnappy; do echo "== $l (iOSSupport)"; limit 20 ./kinds-catalyst $l /System/iOSSupport | cut -c1-300; echo "status ${PIPESTATUS[0]}"; done
exit 0
