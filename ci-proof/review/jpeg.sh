#!/usr/bin/env bash
# Image destination without an encoder: the fix, master and mutants. usage: jpeg.sh <fixed tree> <master tree>
set -u
H=$(cd "$(dirname "$0")" && pwd); J=$(realpath "$1"); M=$(realpath "$2"); run=$(mktemp -d); bad=0
export OBJC_RUNTIME=gcc OBJC_LIBS="-lobjc -lpthread"
echo "tested cocotron $(git -C "$J" rev-parse HEAD), master $(git -C "$M" rev-parse HEAD)"; clang --version | head -1
expect() { # expect pass|fail name pattern... -- cmd... ; fail means exit 1 and every pattern in the log
	local want=$1 name=$2 rc p good=1 patterns=(); shift 2
	while [ "$1" != -- ]; do patterns+=("$1"); shift; done; shift
	"$@" >"$run/$name.log" 2>&1; rc=$?
	if [ "$want" = pass ]; then [ $rc = 0 ] || good=0; else [ $rc = 1 ] || good=0; fi
	for p in "${patterns[@]}"; do grep -q -- "$p" "$run/$name.log" || good=0; done
	if [ $good = 1 ]; then echo "ok   $name (want $want, exit $rc)"; grep -E '^(PASS|FAIL)|public\.(jpeg-2000|heic)' "$run/$name.log" | cut -c1-150 | sed 's/^/       /'
	else echo "BAD  $name (want $want, exit $rc)"; tail -40 "$run/$name.log"; bad=1; fi
}
JT=$J/tests/onyx2d-image-destination-no-encoder-host.sh
passes=('^public.jpeg-2000: Finalize 0, 0 bytes' '^public.heic: Finalize 0, 0 bytes' '^PASS: 0 failures (JPEG on)' '^PASS: 0 failures (JPEG off)')
j2k='^FAIL: public.jpeg-2000: Finalize returned 1 with 0 bytes'; heic='^FAIL: public.heic: Finalize returned 1 with 0 bytes'
null='^FAIL: an encoder that is NULL was ended or freed'; repr='^FAIL: public.jpeg-2000: the representation is data'
expect pass fix "${passes[@]}" -- "$JT"
expect fail master "$j2k" "$heic" "$repr" -- env SRC_DIR="$M" "$JT"
expect pass finalize-failure '^PASS' -- "$J/tests/appkit-bitmapimagerep-finalize-failure.sh"
mut() { # mut name file old new pattern...
	local name=$1 file=$2 old=$3 new=$4 m=$run/mut-$1; shift 4; mkdir -p "$m"; cp -r "$J/Onyx2D" "$J/AppKit" "$m/"
	python3 -I "$H/mutate.py" "$m/$file" "$old" "$new" || { echo "BAD  $name not applied"; bad=1; return; }
	expect fail "mutant-$name" "$@" -- env SRC_DIR="$m" "$JT"
}
D=Onyx2D/O2ImageDestination.m
mut finalize-true $D 'return written;' 'return true;' "$j2k" "$heic"
mut only-jpeg2000 $D 'self->_encoder != NULL;' 'self->_type != O2ImageFileJPEG2000;' "$heic"
mut representation-ignores AppKit/NSBitmapImageRep.m 'return written ? result : nil;' 'return result;' "$repr"
mut no-second-call-guard $D 'switch (written ? self->_type : O2ImageFileUnknown)' 'switch (self->_type)'
[ $bad = 0 ] && echo "VERDICT JPEG: PASS" || echo "VERDICT JPEG: FAIL"; exit $bad
