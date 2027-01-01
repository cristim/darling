# Compiler output stays in a file that is neither printed nor uploaded.
if ! clang -w -fno-objc-arc -framework Foundation -framework AppKit -framework CoreGraphics \
    -framework PDFKit -lobjc -o m m.m > m.cc.log 2>&1; then echo "build failed"; exit 1; fi
echo "build ok"
./m > m.out 2>/dev/null &
pid=$!
( sleep 60; kill -9 $pid ) > /dev/null 2>&1 &
wait $pid
rc=$?
grep -E '^(R [0-9]|DONE)' m.out
echo "exit $rc"
