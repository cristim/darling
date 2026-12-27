for t in appkit-textview-delete-undo appkit-fix-paragraph-style appkit-textview-paragraph-style-edit; do clang -w $t.m -framework AppKit -o $t && ./$t; echo "RC $? $t"; done
exit 0
