ulimit -c 0
cd "$(dirname "$0")" || exit 1
F="-framework Foundation -framework CoreGraphics -framework CoreText"
t() { name=$1; shift; echo "=== $name"; if clang -w -fno-objc-arc "$@" $F -o "$TMPDIR/$name"; then "$TMPDIR/$name"; echo "exit $?"; else echo "compile failed"; fi; }
t apple glyphprobe.m
t new -DOURS glyphprobe.m stubs.m newpdf/src/*.m -Istubs -Inewpdf/include -Inewpdf/src
t old -DOURS glyphprobe.m stubs.m oldpdf/src/*.m -Istubs -Ioldpdf/include -Ioldpdf/src
echo "=== done"
