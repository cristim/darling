#!/bin/bash
# Each part is built natively and for Mac Catalyst; one part that does not compile does not stop the others.
cd "$(dirname "$0")/probe" || exit 1
sdk=$(xcrun --show-sdk-path); arch=$(uname -m)
one() {
  local name=$1 kind=$2 target=$arch-apple-macosx26.0 flags=()
  if [ "$kind" = catalyst ]; then
    target=$arch-apple-ios26.0-macabi
    flags=(-Fsystem "$sdk/System/iOSSupport/System/Library/Frameworks" -I "$sdk/System/iOSSupport/usr/lib/swift" -L "$sdk/System/iOSSupport/usr/lib/swift")
  fi
  mkdir -p "$name-$kind"; cp "$name.swift" "$name-$kind/main.swift"
  { echo "=== $name $kind"
    if swiftc -sdk "$sdk" -target "$target" "${flags[@]}" "$name-$kind/main.swift" -o "$name-$kind/run" 2>&1 | grep error: ; then :; fi
    [ -x "$name-$kind/run" ] && { perl -e 'alarm 40; exec @ARGV' "$name-$kind/run" 2>&1; echo "exit $?"; }
  } > "$name-$kind.log"
}
for part in family mode control; do for kind in macos catalyst; do one $part $kind & done; done
clang -fobjc-arc keys.m -framework Foundation -o keys && { echo "=== keys macos"; ./keys; }
clang -fobjc-arc -target "$arch-apple-ios26.0-macabi" -isysroot "$sdk" keys.m -framework Foundation -o keys-catalyst && { echo "=== keys catalyst"; ./keys-catalyst; }
wait; cat ./*.log
