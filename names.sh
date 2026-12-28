# Exported names of a build under the ABI name SwiftUI. If the compiler cannot build that next to Apple's
# SwiftUI, SwiftUJ: the same length and words, so the mangled names differ in that one letter.
cp Package.swift ../Package.swift.kept
for abi in SwiftUI SwiftUJ; do
  cp ../Package.swift.kept Package.swift
  python3 -I ../kit/abi.py $abi
  swift build -c debug -Xswiftc -continue-building-after-errors --target OpenSwiftUI --scratch-path ../names-$abi > ../build.log 2>&1 && rc=0 || rc=$?
  [ $rc = 0 ] && break
  echo "== build as $abi failed"
  grep -nE '(^|[: ])error: |^[0-9]+\.[[:space:]]|While |Assertion|LLVM ERROR|Cross-reference' ../build.log | cut -c1-400 | head -60
done
cp ../Package.swift.kept Package.swift
[ $rc = 0 ] || exit 1
echo "== built as $abi"
find ../names-$abi \( -path '*/OpenSwiftUI.build/*.o' -o -path '*/OpenSwiftUICore.build/*.o' \) -exec nm -gUm {} + | sed "s/7$abi/7SwiftUI/g" > ../nm.txt
echo "== names"; python3 -I ../kit/names.py ../kit/wanted.txt ../nm.txt
