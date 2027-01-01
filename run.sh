# Compiler output stays in a file that is neither printed nor uploaded.
for n in p t; do
    if clang -w -fno-objc-arc -framework Foundation -framework AppKit -framework CoreGraphics -framework PDFKit \
        -lobjc -o "$n" "$n.m" > "$n.cc.log" 2>&1; then echo "build $n ok"; else echo "build $n failed"; continue; fi
    ./"$n" > "$n.out" 2>/dev/null &
    pid=$!
    ( sleep 60; kill -9 $pid ) > /dev/null 2>&1 &
    wait $pid
    rc=$?
    grep -E '^(R [0-9]|DONE|FAIL|PASS)' "$n.out"
    echo "exit $n $rc"
done
