for f in t sep; do clang -w $f.m -framework AppKit -o $f && ./$f; echo "RC $f $?"; done; exit 0
