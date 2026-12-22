# The remaining host tests of the PDF branch, and of the already merged tiled-image change it is built on.
. "$(dirname "$0")/../common.sh"
head_is 46a28823b
mkdir -p "$OUT/bitmap"
git -C "$W" archive dbbfc47a6 CoreGraphics Onyx2D tests | tar -x -C "$OUT/bitmap"
one() { # label script
	timeout 900 sh -c 'case $(head -1 "$1") in *bash*) exec bash "$1" ;; *) exec sh "$1" ;; esac' _ "$2" >"$OUT/$1.log" 2>&1
	local r=$?
	echo "$1: rc=$r $(grep -E '^(PASS|FAIL)|^ok|passed|failed' "$OUT/$1.log" | tail -2 | tr '\n' ' ')"
	[ $r -eq 0 ] || { fail "$1"; tail -20 "$OUT/$1.log"; }
}
one pdf-rasterizer "$W/tests/onyx2d-single-sample-centre-host.sh"
one pdf-image-encode "$W/tests/onyx2d-image-pdf-encode.sh"
one bitmap-tiled "$OUT/bitmap/tests/coregraphics-context-draw-tiled-image-host.sh"
one bitmap-rasterizer "$OUT/bitmap/tests/onyx2d-single-sample-centre-host.sh"
verdict
