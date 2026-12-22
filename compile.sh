#!/usr/bin/env bash
# usage: compile.sh : programs/*.swift to objects/*.o.
set -euo pipefail
export sdk=$PWD/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
[[ -d $sdk ]]
mkdir -p objects
check() {
	local program=$1 name flags=()
	name=$(basename "$program" .swift)
	! grep -q '^@main' "$program" || flags=(-parse-as-library)
	if swiftc -c "$program" -o "objects/$name.o" -Onone -target arm64-apple-macosx26.0 -sdk "$sdk" -module-name main -swift-version 5 \
		"${flags[@]}" -resource-dir build/swift-resource -I build/swift-overlay-modules/arm64 \
		-I src/external/swift/stdlib-modules -module-cache-path build/program-cache \
		-Xcc -iframework -Xcc "$sdk/System/Library/Frameworks/CoreServices.framework/Frameworks" \
		-Xcc -fmodule-map-file="$PWD/src/external/swift/overlays/shims/overlay-shims.modulemap" \
		@build/src/external/swift/openswiftui-test-flags.rsp > "$name.log" 2>&1
	then echo "ok: $name"
	else echo "FAIL: $name"$'\n'"$(grep 'error:' "$name.log" | sort -u | head -12)"; fi
}
export -f check
printf '%s\0' programs/*.swift | xargs -0 -P 4 -I{} bash -c 'check "$1"' _ {}
# The guest job reports a program that did not compile as not-built.
[[ -n $(ls objects) ]]
