. "$(dirname "$0")/../common.sh"
head_is 6312d78407fcec06ebd9480a838d19c2af227546
export TMPDIR=$OUT
BASE=7da74e87d
TV=AppKit/NSTextView.subproj/NSTextView.m
FM=AppKit/NSFontManager.m
UF=AppKit/UIFont.m
mkdir -p "$OUT/base" "$OUT/mut"
for f in $TV $FM $UF; do git -C "$W" show "$BASE:$f" >"$OUT/base/$(basename "$f")" || fail "no base $f"; done
T=$W/tests/appkit-uifont-attribute-readers.sh
if bash "$T" >"$OUT/host.log" 2>&1; then echo "after: $(tail -1 "$OUT/host.log")"; else fail "host test"; tail -30 "$OUT/host.log"; fi
bash "$T" "$OUT/base/NSTextView.m" "$OUT/base/NSFontManager.m" "$OUT/base/UIFont.m" >"$OUT/host.log" 2>&1
r=$?
n=$(grep -c '^FAIL: line' "$OUT/host.log")
if [ $r = 1 ] && [ "$n" -gt 0 ]; then echo "before: $n checks failed"; grep '^FAIL' "$OUT/host.log"; else fail "before: exit $r, $n failed checks"; tail -30 "$OUT/host.log"; fi
caught=0 total=0
mutate() { # name file old new occurrence
	total=$((total + 1))
	local tv=$W/$TV fm=$W/$FM uf=$W/$UF out=$OUT/mut/$(basename "$2")
	python3 -I "$q/replace.py" "$W/$2" "$out" "$3" "$4" $(($5 - 1)) || { fail "$1: not applied"; return; }
	case $2 in "$TV") tv=$out;; "$FM") fm=$out;; "$UF") uf=$out;; esac
	timeout 60 bash "$T" "$tv" "$fm" "$uf" >"$OUT/host.log" 2>&1
	local r=$?
	if [ $r = 1 ] && grep -q '^FAIL: line' "$OUT/host.log"; then
		caught=$((caught + 1)); echo "mutation $1: caught, $(grep -c '^FAIL: line' "$OUT/host.log") checks failed"
	else fail "$1: not caught (exit $r)"; tail -5 "$OUT/host.log"; fi
}
for i in 1 2 3 4 5 6 7 8; do
	line=$(grep -n '_NSFontUnwrappingUIFont(' "$W/$TV" | sed -n "${i}p" | cut -d: -f1)
	mutate "NSTextView.m:$line" "$TV" '_NSFontUnwrappingUIFont(' '(' "$i"
done
mutate "NSFontManager.m setSelectedAttributes:" "$FM" '_NSFontUnwrappingUIFont(' '(' 1
mutate "unwrap answers the value" "$UF" '? [value _wrappedFont] : value' '? value : value' 1
mutate "unwrap drops other values" "$UF" '? [value _wrappedFont] : value' '? [value _wrappedFont] : nil' 1
[ $caught = $total ] && [ $total = 11 ] || fail "$caught of $total mutations caught, 11 expected"
verdict
