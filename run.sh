#!/bin/bash
# Compiles each file of probe/ and tests/ against the runner's public SDK and runs it. Prints the files' own lines and,
# for one that does not compile, only the error lines (no notes: those can quote the SDK's declarations).
cd "$(dirname "$0")" || exit 1; sw_vers; swiftc --version 2>&1 | head -1; mkdir -p out; bad=0; yes=; no=
build(){ swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" "${@:3}" -o "out/$1" "$2" > "out/$1.txt" 2>&1 & limit $!; }
# Waits at most ${LIMIT:-60} seconds for a process.
limit(){ local n=0; while kill -0 "$1" 2>/dev/null; do
    if [ $n -ge "${LIMIT:-60}" ]; then kill -9 "$1"; wait "$1" 2>/dev/null; echo "TIMED OUT"; return 124; fi
    sleep 1; n=$((n + 1)); done; wait "$1"; }
errors(){ grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "out/$1.txt" | sort -u | head -8 | cut -c1-300; }
for t in probe/*.swift tests/*.swift; do n=$(basename "$t" .swift); echo "== $n"; ok=
  if build "$n" "$t"; then ok=1; else echo "DOES NOT COMPILE"; errors "$n"
    if [ "$n" = appintents_appkit ]; then echo "-- again with -enable-cross-import-overlays"
      if build "$n" "$t" -Xfrontend -enable-cross-import-overlays; then ok=1; else echo "DOES NOT COMPILE"; errors "$n"; fi; fi
  fi
  if [ -z "$ok" ]; then no="$no $n"; bad=1; continue; fi
  yes="$yes $n"; "out/$n" > "out/$n.out" 2>/dev/null & limit $!; rc=$?
  head -40 "out/$n.out" | cut -c1-300; echo "RC $n $rc"; [ $rc = 0 ] || bad=1
done
echo "COMPILED:$yes"; echo "NOT COMPILED:$no"; echo "ALL DONE bad=$bad"
