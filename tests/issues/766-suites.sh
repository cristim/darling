#!/bin/bash
# darling#766: the test suites of mio and tokio (open source), built on a Mac and run there first.
# usage: 766-suites.sh. Prints every program that does not pass.
base=https://raw.githubusercontent.com/cristim/darling/6ba03acc57447e2edae53f5770eb3e10c6d0cb75
case $(uname -m) in arm64) cpu=aarch64 sum=91071d230e1269af00a5e2bfc0303da76e729f1079a1061e047dc50f862cd4c0;; *) cpu=x86_64 sum=6f551fdd4470a182af9d78b110a078c0fa2774ada8ed870849df913549289339;; esac
case $PWD in */before) echo "SKIP: runs in the after arm only"; exit 0;; esac
work=$(mktemp -d) && cd "$work" || exit 1
curl -fsSL --retry 2 -m 120 -o s.tar.gz "$base/suites-$cpu.tar.gz" || { echo "SKIP: no download"; exit 0; }
[ "$(shasum -a 256 s.tar.gz | cut -d' ' -f1)" = "$sum" ] || { echo "FAIL: wrong checksum"; exit 1; }
tar -xzf s.tar.gz || exit 1
bad=0
for program in $cpu/*; do
	name=${program##*/}
	"$program" --test-threads=1 > "$name.log" 2>&1 & pid=$!
	n=0; while kill -0 $pid 2> /dev/null && [ $n -lt 40 ]; do sleep 1; n=$((n + 1)); done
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
