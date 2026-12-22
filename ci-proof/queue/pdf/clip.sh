# PDF context: clip bounding box and a repeated image. Before fails, after passes, each mutant fails.
. "$(dirname "$0")/../common.sh"
head_is 46a28823b
t=$W/tests/coregraphics-pdf-context-clip-bounding-box-host.sh
run() { # label srcdir want(pass|fail)
	ONYX2D_SRC_DIR=$2 timeout 600 bash "$t" >"$OUT/$1.log" 2>&1
	local r=$?
	echo "$1: rc=$r"
	grep -E '^(PASS|FAIL)|error:' "$OUT/$1.log" | head -3 | sed 's/^/    /'
	if [ "$3" = pass ]; then
		[ $r -eq 0 ] || fail "$1"
	else
		[ $r -ne 0 ] && [ $r -ne 124 ] && grep -q '^FAIL' "$OUT/$1.log" || fail "$1"
	fi
}
mkdir -p "$OUT/base"
for f in O2Context.m O2PDFContext.m; do git -C "$W" show "$BASE:Onyx2D/$f" >"$OUT/base/$f" || fail "no base $f"; done
run before "$OUT/base" fail
run after "$W/Onyx2D" pass
for m in no-override encode-every-time refused-not-cached no-standardize; do
	d=$OUT/mut-$m
	mkdir -p "$d"
	cp "$W/Onyx2D/O2Context.m" "$W/Onyx2D/O2PDFContext.m" "$d/"
    python3 -I - "$d/O2PDFContext.m" "$m" <<'PY' || fail "mutation not applied"
import sys
f, m = sys.argv[1:3]
old, new = {'no-override': ('- (O2Rect) deviceBounds {', '- (O2Rect) unused {'),
            'encode-every-time': ('image == _repeatedImage ? _repeatedName : nil', 'nil'),
            'refused-not-cached': ('_repeatedRefused = image == _repeatedImage;', ';'),
            'no-standardize': ('return O2RectMake(MIN(box.origin.x', 'return box; return O2RectMake(MIN(box.origin.x')}[m]
s = open(f).read()
assert s.count(old) == 1, m
open(f, 'w').write(s.replace(old, new))
PY
	run "mut-$m" "$d" fail
done
verdict
