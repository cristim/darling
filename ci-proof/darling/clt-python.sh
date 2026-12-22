#!/usr/bin/env bash
# darling#1500: the darling-cli requirement test, before, after and mutated. Builds nothing.
s=${OUT:?}
w=${DARLING_CLT:?}
sha=ad0ba188b4c425152b282891acb86d5f3c5f310e
fail=0
result() { echo "RESULT $1: $2"; [ "$2" = ok ] || fail=1; }
echo "tested SHA $sha"
t=$(mktemp -d "$s/tree.XXXXXX") || exit 1
git -C "$w" archive "$sha" -- debian rpm tests/rpm-packaging.py src/xcselect | tar -x -C "$t" || { echo "VERDICT: FAIL"; rm -rf "$t"; exit 1; }
# the text checks of rpm-packaging.py (the rest of the file builds packages)
cat > "$t/text-checks.py" <<'PY'
import runpy, sys, unittest
spec = runpy.run_path(sys.argv[1])['SpecText']
result = unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(spec))
sys.exit(not result.wasSuccessful() or bool(result.skipped))
PY
restore() { git -C "$w" show "$sha:$1" > "$t/$1"; }

# run <name> <expected exit>; a failure has to be the new test and nothing else
run() {
	out=$(python3 -I "$t/text-checks.py" "$t/tests/rpm-packaging.py" 2>&1); rc=$?
	echo "--- $1 (exit $rc)"; echo "$out"
	ok=ok
	[ $rc = "$2" ] || ok=BAD
	if [ "$2" = 1 ]; then
		grep -q '^FAIL: test_cli_requires_the_interpreter' <<<"$out" && grep -qx 'FAILED (failures=1)' <<<"$out" || ok=BAD
	fi
	result "$1" $ok
}
# edit <file> <sed expression>: fails the run when the expression changes nothing
edit() {
	sed -i "$2" "$t/$1"
	if git -C "$w" show "$sha:$1" | cmp -s - "$t/$1"; then result "edit of $1 applied" BAD; fi
}
base() { git -C "$w" show "$sha^:$1" > "$t/$1"; }

run after 0
base debian/control; base rpm/SPECS/darling.spec
run before 1
restore debian/control
run "mutation: rpm requirement removed" 1
restore rpm/SPECS/darling.spec
base debian/control
run "mutation: debian dependency removed" 1
restore debian/control
edit debian/control 's/, darling-cli-python2-common, darling-python2$/, darling-cli-python2-common, darling-python2 | darling-core/'
run "mutation: debian alternative" 1
restore debian/control
edit rpm/SPECS/darling.spec 's/ darling-cli-python2-common darling-python2$/ darling-cli-python2-common (darling-python2 or darling-core)/'
run "mutation: rpm alternative" 1
restore rpm/SPECS/darling.spec

rm -rf "$t"
[ $fail = 0 ] && echo "VERDICT: PASS" || echo "VERDICT: FAIL"
exit $fail
