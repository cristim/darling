# CGContextDrawTiledImage: before (the stub) fails, after passes and every mutant is caught.
. "$(dirname "$0")/../common.sh"
head_is 46a28823b
t=$W/tests/coregraphics-context-draw-tiled-image-host.sh
run() { # label srcdir want-rc(0|1) pattern
	local log=$OUT/$1.log r verdict=as-expected
	CG_SRC_DIR=$2 timeout 600 bash "$t" >"$log" 2>&1
	r=$?
	{ [ "$r" -eq "$3" ] && grep -qE "$4" "$log"; } || { verdict=UNEXPECTED; rc=1; }
	echo "$1: rc=$r $verdict fails=$(grep -c '^FAIL ' "$log")"
	grep -E '^(PASS|FAIL)|error:' "$log" | head -4 | sed 's/^/    /'
}
mkdir -p "$OUT/base"
git -C "$W" show "$BASE:CoreGraphics/CGContext.m" >"$OUT/base/CGContext.m" || fail "no base source"
run before "$OUT/base" 1 '^FAIL identity'
run after "$W/CoreGraphics" 0 '^PASS:'
for m in grid-at-clip antialias no-restore one-short no-cap no-standardize small-cap no-repeat no-pool; do
	d=$OUT/mut-$m
	mkdir -p "$d"
	cp "$W/CoreGraphics/CGContext.m" "$d/"
	if python3 -I "$q/pdf/mutate-tiled.py" "$d" "$m"; then
		want='^FAIL '
		# without the cap every case still tiles correctly; only the bound catches it
		[ "$m" = no-cap ] && want='^FAIL: the number of tiles is not bounded'
		[ "$m" = small-cap ] && want='^FAIL 2x2 tiles'
		run "mut-$m" "$d" 1 "$want"
	else fail "mut-$m: not applied"; fi
done
verdict
