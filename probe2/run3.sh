ulimit -c 0
cd "$(dirname "$0")" || exit 1
echo "=== final"
if clang -w -fno-objc-arc final/test.m stubs.m final/src/*.m -Istubs -Ifinal/include -Ifinal/src -framework Foundation -framework CoreGraphics -framework CoreText -o "$TMPDIR/final"; then "$TMPDIR/final"; echo "exit $?"; else echo "compile failed"; fi
echo "=== done"
