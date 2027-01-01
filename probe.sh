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
echo "## method check"
a=$(one macos 11.0 14.0 env); echo "$a"
b=$(one macos 11.0 14.3 env); echo "$b"
case "$a" in *sdkset=0x07e70901*) ;; *) echo "METHOD CHECK FAILED for 14.0"; exit 1 ;; esac
case "$b" in *sdkset=0x07e70e01*) ;; *) echo "METHOD CHECK FAILED for 14.3"; exit 1 ;; esac
echo "## the newest set this system knows"
one macos 11.0 99.0 env
echo "## macos"
series macos 11.0 "$MAC" env

echo "## mac-catalyst"
if build mac-catalyst macosx x86_64-apple-ios14.0-macabi; then
    one mac-catalyst 14.0 99.0 env
    series mac-catalyst 14.0 "$IOS" env
fi

echo "## simulators"
xcrun simctl list runtimes
# sim NAME SDKNAME TARGET LOWEST VERSIONS RUNTIME-PREFIX
sim() {
    local udid
    udid=$(xcrun simctl list -j devices available | python3 -I -c '
import json, re, sys
found = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    m = re.search(r"SimRuntime\." + sys.argv[1] + r"-([\d-]+)$", runtime)
    if m and devices:
        found.append(([int(x) for x in m[1].split("-")], devices[0]["udid"], runtime))
if found:
    version, udid, runtime = max(found)
    print(udid)
    print("runtime", runtime, file=sys.stderr)
' "$6")
    [ -n "$udid" ] || { echo "$1: no simulator runtime with a device"; return; }
    build "$1" "$2" "$3" || { echo "$1: build failed"; return; }
    xcrun simctl boot "$udid" && xcrun simctl bootstatus "$udid" >/dev/null || { echo "$1: boot failed"; return; }
    one "$1" "$4" 99.0 xcrun simctl spawn "$udid"
    series "$1" "$4" "$5" xcrun simctl spawn "$udid"
    xcrun simctl shutdown "$udid"
}
sim ios-simulator iphonesimulator x86_64-apple-ios14.0-simulator 14.0 "$IOS" iOS
sim tvos-simulator appletvsimulator x86_64-apple-tvos14.0-simulator 14.0 "$IOS" tvOS
sim watchos-simulator watchsimulator x86_64-apple-watchos7.0-simulator 7.0 "$WATCH" watchOS
sim visionos-simulator xrsimulator x86_64-apple-xros1.0-simulator 1.0 "$VISION" xrOS
echo "## end"
