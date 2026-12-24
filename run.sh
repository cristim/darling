#!/bin/bash
# darling#766: the test suites of mio and tokio (open source), built on a Mac and run there first.
# usage: 766-suites.sh; URL and sums are filled in below. Prints every program that does not pass.
base=@BASE@
case $(uname -m) in arm64) cpu=aarch64 sum=@ARM@;; *) cpu=x86_64 sum=@X86@;; esac
work=$(mktemp -d) && cd "$work" || exit 1
curl -fsSL --retry 2 -m 120 -o s.tar.xz "$base/suites-$cpu.tar.xz" || { echo "SKIP: no download"; exit 0; }
[ "$(shasum -a 256 s.tar.xz | cut -d' ' -f1)" = "$sum" ] || { echo "FAIL: wrong checksum"; exit 1; }
tar -xJf s.tar.xz || exit 1
bad=0
for program in $cpu/*; do
	name=${program##*/}
	"$program" --test-threads=1 > "$name.log" 2>&1 & pid=$!
	n=0; while kill -0 $pid 2> /dev/null && [ $n -lt 60 ]; do sleep 1; n=$((n + 1)); done
	if kill -0 $pid 2> /dev/null; then kill -9 $pid; wait $pid 2> /dev/null; code=timeout; else wait $pid; code=$?; fi
	echo "$name: $code: $(grep '^test result' "$name.log")"
	[ "$code" = 0 ] && continue
	bad=$((bad + 1))
	grep -E '^test .*FAILED' "$name.log"
	grep -A3 'panicked at' "$name.log" | head -12
	[ "$code" = timeout ] && tail -1 "$name.log"
done
echo "$bad programs did not pass"
exit $((bad != 0))
