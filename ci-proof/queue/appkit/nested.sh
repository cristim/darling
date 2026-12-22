. "$(dirname "$0")/../common.sh"
head_is bded54dce
export TMPDIR=$OUT
T=$W/tests/appkit-print-operation-nesting.sh
git -C "$W" show ae8881724:AppKit/NSPrintOperation.m >"$OUT/base.m" || fail "no base source"
if bash "$T" >"$OUT/host.log" 2>&1; then echo "after: $(tail -1 "$OUT/host.log")"; else fail "host test"; tail -20 "$OUT/host.log"; fi
bash "$T" "$OUT/base.m" >"$OUT/host.log" 2>&1
r=$?
n=$(grep -c '^FAIL: line' "$OUT/host.log")
if [ $r = 1 ] && [ "$n" -gt 0 ]; then echo "before: $n checks failed"; else fail "before: exit $r, $n failed checks"; tail -20 "$OUT/host.log"; fi
caught=0
mutate() {
	unique "$W/AppKit/NSPrintOperation.m" "$OUT/mut.m" "$2" "$3" || { fail "$1: not applied"; return; }
	timeout 60 bash "$T" "$OUT/mut.m" >"$OUT/host.log" 2>&1
	local r=$?
	if [ $r = 1 ] && grep -q '^FAIL: line' "$OUT/host.log"; then
		caught=$((caught + 1)); echo "mutation $1: caught, $(grep -c '^FAIL: line' "$OUT/host.log") checks failed"
	else fail "$1: not caught (exit $r)"; tail -5 "$OUT/host.log"; fi
}
mutate self-guard '    if (NS_EXTRA(NSPrintOperation, self)->_running)
        return NO;' ''
mutate outer-running 'current != nil && NS_EXTRA(NSPrintOperation, current)->_running' 'current != nil'
mutate set-running '->_running = YES;' '->_running = NO;'
mutate clear-running '->_running = NO;' '->_running = YES;'
mutate restore-current '[NSPrintOperation setCurrentOperation: outer];' ''
mutate restore-view '[NSView _setViewBeingPrinted: outerView];' ''
mutate release-outer '[outer release];' ''
mutate retain-outer '[current retain]' 'current'
[ $caught = 8 ] || fail "$caught of 8 mutations caught"
verdict
