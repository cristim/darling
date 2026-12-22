. "$(dirname "$0")/../common.sh"
head_is e4b8fcbe32156ca9c5158aefc20518a34eca6640
export TMPDIR=$OUT
BASE=34d5320580091ff952fe5c741ef77d40e7b55b46
UF=src/private-frameworks/UIFoundation
LM=$UF/src/NSLayoutManager.m
TC=$UF/src/NSTypesetter_concrete.m
mkdir -p "$OUT/base" "$OUT/mut"
for f in $LM $TC; do git -C "$W" show "$BASE:$f" >"$OUT/base/$(basename "$f")" || fail "no base $f"; done
T=$W/tests/uifoundation-typesetter-uifont.sh
if bash "$T" >"$OUT/host.log" 2>&1; then echo "after: $(tail -1 "$OUT/host.log")"; else fail "host test"; tail -30 "$OUT/host.log"; fi
bash "$T" "$OUT/base/NSLayoutManager.m" "$OUT/base/NSTypesetter_concrete.m" >"$OUT/host.log" 2>&1
r=$?
n=$(grep -c '^FAIL: line' "$OUT/host.log")
if [ $r = 1 ] && [ "$n" -gt 0 ]; then echo "before: $n checks failed"; grep '^FAIL' "$OUT/host.log"; else fail "before: exit $r, $n failed checks"; tail -30 "$OUT/host.log"; fi
caught=0 total=0
mutate() { # name file old new occurrence how(checks|abort)
	total=$((total + 1))
	local lm=$W/$LM tc=$W/$TC out=$OUT/mut/$(basename "$2")
	python3 -I "$q/replace.py" "$W/$2" "$out" "$3" "$4" $(($5 - 1)) || { fail "$1: not applied"; return; }
	case $2 in "$LM") lm=$out;; "$TC") tc=$out;; esac
	timeout 60 bash "$T" "$lm" "$tc" >"$OUT/host.log" 2>&1
	local r=$?
	if [ "$6" = checks ] && [ $r = 1 ] && grep -q '^FAIL: line' "$OUT/host.log"; then
		caught=$((caught + 1)); echo "mutation $1: caught, $(grep -c '^FAIL: line' "$OUT/host.log") checks failed"
	elif [ "$6" = abort ] && { [ $r = 134 ] || [ $r = 139 ]; } && ! grep -q 'BUILD FAILED' "$OUT/host.log"; then
		caught=$((caught + 1)); echo "mutation $1: caught, the probe died on the unknown selector (exit $r)"
	else fail "$1: not caught (exit $r)"; tail -5 "$OUT/host.log"; fi
}
mutate "no unwrap" "$LM" 'font = [(id) font _wrappedFont];' ';' 1 checks
mutate "ask every font" "$LM" '[font respondsToSelector: @selector(_wrappedFont)]' 'YES' 1 abort
for i in 1 2 3 4; do
	mutate "NULL selector in call $i" "$TC" '_positionOfGlyph(_font, @selector(positionOfGlyph:precededByGlyph:isNominal:),' '_positionOfGlyph(_font, 0,' "$i" checks
done
[ $caught = $total ] && [ $total = 6 ] || fail "$caught of $total mutations caught, 6 expected"
verdict
