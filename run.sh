# Compiler output stays in a file that is neither printed nor uploaded.
go() { # name, clang arguments...
    n=$1; shift
    if clang -w -fno-objc-arc "$@" -framework Foundation -framework AppKit -framework CoreGraphics \
        -framework PDFKit -lobjc -o "$n" > "$n.cc.log" 2>&1; then echo "build $n ok"; else echo "build $n failed"; return; fi
    ./"$n" > "$n.out" 2>/dev/null &
    pid=$!
    ( sleep 60; kill -9 $pid ) > /dev/null 2>&1 &
    wait $pid
    rc=$?
    grep -E '^(R [0-9]|DONE|FAIL|PASS)' "$n.out"
    echo "exit $n $rc"
}
go apple t.m
go q q.m
for v in old new last first; do
    go "$v" -DoutlineItemForSelection=ourOutlineItemForSelection -include shim.h t.m "$v.m" shim.m
done
