# Compiler output stays in a file that is neither printed nor uploaded.
go() { # name, sources...
    n=$1; shift
    if clang -w -fno-objc-arc -include shim.h -framework Foundation -framework AppKit -framework CoreGraphics \
        -framework PDFKit -lobjc -o "$n" "$@" > "$n.cc.log" 2>&1; then echo "build $n ok"; else echo "build $n failed"; return; fi
    ./"$n" > "$n.out" 2>/dev/null &
    pid=$!
    ( sleep 60; kill -9 $pid ) > /dev/null 2>&1 &
    wait $pid
    rc=$?
    grep -E '^(R [0-9]|DONE|FAIL|PASS)' "$n.out"
    echo "exit $n $rc"
}
go q q.m shim.m
for v in old new last; do go "$v" u.m "$v.m" shim.m; done
