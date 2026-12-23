#!/bin/bash
# CI proof only, not for upstream. Builds each commit listed in proof/items.tsv and syntax-checks the tests it changes.
# items.tsv: kind (darling, or a submodule: foundation|corefoundation|cocotron) <TAB> name <TAB> commit <TAB> build targets joined with + <TAB> changed files, separated by spaces
set -uo pipefail
root=$PWD; here=$(cd "$(dirname "$0")" && pwd); out=$here/out; mkdir -p "$out"; fail=0
fork=https://github.com/${GITHUB_REPOSITORY_OWNER}; base=$(git rev-parse HEAD)
summary() { echo "$*" | tee -a "$out/summary.txt"; }

tests() { # repository dir, a source in the same library whose flags to use, files
  python3 -I "$here/check-tests.py" "$root" "$@"
}

while IFS=$'\t' read -r kind name commit target files; do
  [ -n "$kind" ] || continue
  log=$out/$(echo "$name" | tr '/' '_').log
  # A framework split per architecture has no target of its own name; the directory always has "all".
  # A target with a slash is a directory of the tree, any other a framework.
  dirs=; for t in ${target//+/ }; do case $t in */*) ;; *) t=src/frameworks/$t;; esac; dirs="$dirs $t/all"; done
  if [ "$kind" != darling ]; then
    dir=$root/src/external/$kind
    case $kind in
      foundation) dirs=src/external/foundation/all; like=$dir/src/NSScriptSuiteRegistry.m;;
      corefoundation) dirs=src/external/corefoundation/all; like=$dir/CFURL.c;;
      cocotron) dirs=src/external/cocotron/$target/all; like=$dir/$target/;;
    esac
    git -C "$dir" fetch -q --depth 1 "$fork/darling-$kind.git" "$commit" && git -C "$dir" checkout -q --detach "$commit" || { summary "FAIL $name: no commit"; fail=1; continue; }
  else
    dir=$root; like=${target%%+*}; case $like in */*) ;; *) like=src/frameworks/$like;; esac; like=$root/$like/
    git fetch -q --depth 1 "$fork/darling.git" "$commit" && git checkout -q --detach "$commit" || { summary "FAIL $name: no commit"; fail=1; continue; }
  fi
  echo "::group::$name $commit"
  start=$SECONDS; ninja -C build -k 0 $dirs > "$log" 2>&1; rc=$?; tail -n 5 "$log"
  [ $rc = 0 ] || grep -nE 'error:|FAILED:|undefined|ld: ' "$log" | head -n 60
  warn=0; for f in $files; do n=$(grep -F "$(basename "$f"):" "$log" | grep -cE 'warning:|error:'); [ "$n" = 0 ] || { warn=$((warn + n)); grep -F "$(basename "$f"):" "$log" | grep -E 'warning:|error:' | sort -u | head -n 20; }; done
  trc=0; tests "$dir" "$like" $files > "$log.tests" 2>&1 || trc=$?; cat "$log.tests"
  echo "::endgroup::"
  summary "$([ $rc = 0 ] && [ $trc = 0 ] && [ $warn = 0 ] && echo OK || echo FAIL) $name $commit build=$rc warnings=$warn tests=$trc seconds=$((SECONDS - start))"
  [ $rc = 0 ] && [ $trc = 0 ] && [ $warn = 0 ] || fail=1
  [ "$kind" != darling ] || git checkout -q --detach "$base"
done < "$here/items.tsv"
cat "$out/summary.txt" >> "$GITHUB_STEP_SUMMARY"
exit $fail
