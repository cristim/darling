#!/usr/bin/env bash
# Host tests of pending PDF drawing, URLSession and NSMeasurementFormatter changes.
. "$(dirname "$0")/../../lib.sh"
q=$ci/queue
need clang gcc python3 git openssl timeout make
versions
C=$work/repo
mkdir -p "$C"
clone() { git clone -q --filter=blob:none --no-checkout "https://github.com/$1.git" "$2" || exit 1; }
at() { git -C "$1" worktree add -q --detach "$work/$3" "$2" || exit 1; }
clone cristim/darling-cocotron "$C/cocotron"
clone cristim/darling-foundation "$C/foundation"
clone cristim/darling-cfnetwork "$C/cfnetwork"
clone darlinghq/darling-icu "$C/icu"
clone darlinghq/darling-curl "$C/curl"
at "$C/cocotron" df05dc531 pdf
at "$C/foundation" 7be9a3dce measurement
at "$C/cfnetwork" 064d22a urlsession
at "$C/icu" fc7ba5311945721e2dc2895877a27ce0f9054f7c icu
at "$C/curl" 59e2c57db7fdc34e3481a1639bae28a8f52ca7d5 curl
export BASE=$(git -C "$C/cocotron" rev-parse b30215e1e^)
export ICU=$work/icu/icuSources
export C_CURL=$work/curl
for n in tiled clip others; do W=$work/pdf job "$n" bash "$q/pdf/$n.sh"; done
# the clip test as committed does not declare BOOL, NO or YES; a second run supplies them for information
OBJC_CFLAGS="-DBOOL=_Bool -DNO=0 -DYES=1" W=$work/pdf job clip-with-bool bash "$q/pdf/clip.sh"
W=$work/measurement job measurement bash "$q/pdf/measurement.sh"
C=$work/curl/curl W=$work/urlsession job urlsession bash "$q/pdf/urlsession.sh"
exit $status
