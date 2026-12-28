# check.sh: is each name of symbols.txt exported by the library that was built? Prints one line each.
nm=$(command -v llvm-nm || ls /usr/bin/llvm-nm-* | sort -V | tail -1)
rc=0
while read -r lib symbol; do
  f=$(find build \( -name "$lib" -o -name "${lib}_x86_64" \) -type f -size +8k ! -path '*/CMakeFiles/*' | sort | head -1)
  if [ -z "$f" ]; then echo "NOLIB $lib $symbol"; rc=1; continue; fi
  if "$nm" --defined-only --extern-only "$f" 2>/dev/null | awk '{print $NF}' | grep -qxF -- "$symbol"; then echo "PASS $lib $symbol"
  else echo "MISSING $lib $symbol"; rc=1; fi
done < .ci/symbols.txt
exit $rc
