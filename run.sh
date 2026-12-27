for t in appkit-textview-should-change-undo appkit-textview-delete-undo; do clang -w $t.m -framework AppKit -o $t && ./$t; echo "RC $? $t"; done
exit 0
