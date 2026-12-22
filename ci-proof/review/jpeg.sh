#!/usr/bin/env bash
# Image destination without an encoder: the fix, master and mutants. usage: jpeg.sh <fixed tree> <master tree>
set -u
H=$(cd "$(dirname "$0")" && pwd); J=$(realpath "$1"); M=$(realpath "$2"); run=$(mktemp -d); bad=0
export OBJC_RUNTIME=gcc OBJC_LIBS="-lobjc -lpthread"
echo "tested cocotron $(git -C "$J" rev-parse HEAD), master $(git -C "$M" rev-parse HEAD)"; clang --version | head -1
expect() { # expect pass|fail|crash name pattern... -- cmd... ; fail means exit 1, crash exit 66 (a sanitizer report), and every pattern in the log
	local want=$1 name=$2 rc p good=1 patterns=(); shift 2
	while [ "$1" != -- ]; do patterns+=("$1"); shift; done; shift
	"$@" >"$run/$name.log" 2>&1; rc=$?
	case $want in pass) [ $rc = 0 ];; fail) [ $rc = 1 ];; crash) [ $rc = 66 ];; esac || good=0
	for p in "${patterns[@]}"; do grep -q -- "$p" "$run/$name.log" || good=0; done
	if [ $good = 1 ]; then echo "ok   $name (want $want, exit $rc)"; grep -E '^(PASS|FAIL)|runtime error|#0 .* in O2|public\.(jpeg-2000|heic)' "$run/$name.log" | cut -c1-150 | sed 's/^/       /'
	else echo "BAD  $name (want $want, exit $rc)"; tail -40 "$run/$name.log"; bad=1; fi
}
JT=$J/tests/onyx2d-image-destination-no-encoder-host.sh
passes=('^public.jpeg-2000: Finalize 0, 0 bytes' '^public.heic: Finalize 0, 0 bytes' '^PASS: 0 failures (JPEG on)' '^PASS: 0 failures (JPEG off)')
j2k='^FAIL: public.jpeg-2000: Finalize returned 1 with 0 bytes'; heic='^FAIL: public.heic: Finalize returned 1 with 0 bytes'
png="null pointer of type 'struct O2PNGEncoder'"; repr='^FAIL: public.jpeg-2000: the representation is data'
expect pass fix "${passes[@]}" -- "$JT"
expect crash master "$png" '#0 .* in O2ImageDestinationFinalize' -- env SRC_DIR="$M" "$JT"
expect pass finalize-failure '^PASS' -- "$J/tests/appkit-bitmapimagerep-finalize-failure.sh"
mut() { # mut fail|crash name file old new pattern...
	local want=$1 name=$2 file=$3 old=$4 new=$5 m=$run/mut-$2; shift 5; mkdir -p "$m"; cp -r "$J/Onyx2D" "$J/AppKit" "$m/"
	python3 -I "$H/mutate.py" "$m/$file" "$old" "$new" || { echo "BAD  $name not applied"; bad=1; return; }
	expect "$want" "mutant-$name" "$@" -- env SRC_DIR="$m" "$JT"
}
D=Onyx2D/O2ImageDestination.m
mut fail finalize-true $D 'return written;' 'return true;' "$j2k" "$heic"
g='switch (written ? self->_type : O2ImageFileUnknown)'
mut fail master-but-guarded $D "$g" 'written = true; switch (self->_encoder ? self->_type : O2ImageFileUnknown)' "$j2k" "$heic" "$repr"
mut fail only-jpeg2000 $D "$g" 'written = self->_type != O2ImageFileJPEG2000; switch (self->_encoder ? self->_type : O2ImageFileUnknown)' "$heic"
mut fail representation-ignores AppKit/NSBitmapImageRep.m 'return written ? result : nil;' 'return result;' "$repr"
mut crash no-second-call-guard $D "$g" 'switch (self->_type)' "$png"
[ $bad = 0 ] && echo "VERDICT JPEG: PASS" || echo "VERDICT JPEG: FAIL"; exit $bad
