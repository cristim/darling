#!/bin/bash
# usage: probe.sh. Links sets.c once per platform version and runs each program.
set -u
sw_vers
xcodebuild -version

seq_of() { local major=$1 last=$2 i; for ((i = 0; i <= last; i++)); do printf '%s.%s ' "$major" "$i"; done; }
MAC="$(seq_of 14 6)$(seq_of 15 7)$(seq_of 26 6)27.0"
IOS="$(seq_of 17 6)$(seq_of 18 7)$(seq_of 26 6)27.0"
WATCH="$(seq_of 10 6)$(seq_of 11 6)$(seq_of 26 6)27.0"
VISION="$(seq_of 1 3)$(seq_of 2 6)$(seq_of 26 6)27.0"

# build PLATFORM SDKNAME TARGET: the object and SDK for one platform
build() { SDK=$(xcrun --sdk "$2" --show-sdk-path) && xcrun --sdk "$2" clang -Wall -target "$3" -c sets.c -o "$1.o"; }
link() { xcrun ld -arch x86_64 -platform_version "$1" "$2" "$3" -syslibroot "$SDK" -lSystem -o "p-$1-$2-$3" "$1.o"; }

# one PLATFORM MIN SDK RUNNER...
one() {
    local platform=$1 min=$2 sdk=$3 out
    shift 3
    if ! link "$platform" "$min" "$sdk" 2>link.err; then echo "plat=$platform min=$min sdk=$sdk link-failed $(head -c 200 link.err)"; return; fi
    if out=$("$@" "$PWD/p-$platform-$min-$sdk" 2>run.err); then echo "plat=$platform min=$min sdk=$sdk $out"
    else echo "plat=$platform min=$min sdk=$sdk run-failed $(head -c 200 run.err)"; fi
}
# series PLATFORM LOWEST VERSIONS RUNNER...: the sdk series with the lowest minos, then the minos series with sdk 27.0
series() {
    local platform=$1 low=$2 versions=$3 v
    shift 3
    for v in $versions; do one "$platform" "$low" "$v" "$@"; done
    for v in $versions; do one "$platform" "$v" 27.0 "$@"; done
}

build macos macosx x86_64-apple-macos11.0 || exit 1
echo "## macos gaps"
for v in 14.3 14.6.1 14.7 14.8 14.9 15.6.1 15.8 15.9 26.7; do one macos 11.0 "$v" env; done
echo "## mac-catalyst gaps"
build mac-catalyst macosx x86_64-apple-ios14.0-macabi || exit 1
for v in 17.3 17.6.1 17.7 17.8 17.9 18.8 18.9 26.7; do one mac-catalyst 14.0 "$v" env; done
echo "## end"
