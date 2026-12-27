for t in *.m; do echo "== $t"; clang -w $t -framework AppKit -framework CoreText -o a && ./a; echo "RC $?"; done; exit 0
