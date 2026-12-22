. "$(dirname "$0")/../common.sh"
head_is ae8881724
export TMPDIR=$OUT
build() { clang -O2 -Wall -Werror "${@:2}" -o "$OUT/t" "$1" 2>"$OUT/cc.log"; }
if build "$W/tests/print-page-plan.c" && "$OUT/t"; then echo "after: passes"; else cat "$OUT/cc.log"; fail "host test"; fi
# before: the base has no NSPrintPagePlan.h
mkdir -p "$OUT/before/tests" "$OUT/before/AppKit"
cp "$W/tests/print-page-plan.c" "$OUT/before/tests/"
if build "$OUT/before/tests/print-page-plan.c"; then fail "builds without the header"; else echo "before: $(grep -m1 'error:' "$OUT/cc.log" | sed "s#$OUT/##")"; fi
caught=0
mutate() {
	mkdir -p "$OUT/mut/tests" "$OUT/mut/AppKit"
	cp "$W/tests/print-page-plan.c" "$OUT/mut/tests/"
	unique "$W/AppKit/NSPrintPagePlan.h" "$OUT/mut/AppKit/NSPrintPagePlan.h" "$2" "$3" || { fail "$1: not applied"; return; }
	build "$OUT/mut/tests/print-page-plan.c" -fwrapv || { cat "$OUT/cc.log"; fail "$1: does not build"; return; }
	timeout 10 "$OUT/t" >"$OUT/mut.log" 2>&1
	local r=$?
	if [ $r = 1 ] && grep -q '^line' "$OUT/mut.log"; then
		caught=$((caught + 1)); echo "mutation $1: caught, $(grep -c '^line' "$OUT/mut.log") checks failed"
	else fail "$1: not caught (exit $r)"; fi
}
mutate all-pages 'if (allPages)' 'if (allPages && selectionFirst < 0)'
mutate first-clamp 'selectionFirst > view.first ? selectionFirst : view.first' 'selectionFirst'
mutate last-clamp 'selectionLast < viewLast ? selectionLast : viewLast' 'selectionLast < viewLast ? selectionLast : selectionLast + 0 * viewLast'
mutate empty 'last < span.first ? 0 :' 'last < span.first ? 1 :'
mutate unknown-overflow 'view.first > 0 && view.count > LONG_MAX - view.first ? LONG_MAX' '0 ? 0'
mutate open-end 'view.count == LONG_MAX && selectionLast == LONG_MAX' 'view.count < 0'
mutate fill-last 'return countKnown || allPages;' 'return 1 | countKnown | allPages;'
mutate no-last-page 'allPages || !hasLast ? LONG_MAX : last' 'allPages ? LONG_MAX : hasLast ? last : 1'
mutate count-limit 'page <= selectionLast && hasPage' 'selectionLast > 0 && page < 100 && hasPage'
mutate count-empty 'selectionLast && hasPage(context, page)' 'selectionLast && (hasPage(context, page) || page < 7)'
mutate descending 'descending ? span.first + (span.count - 1 - index) : span.first + index' 'span.first + index + 0 * descending'
[ $caught = 11 ] || fail "$caught of 11 mutations caught"
verdict
