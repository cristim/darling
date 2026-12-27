for t in appkit-fix-paragraph-style appkit-draw-trailing-spacing; do clang -w $t.m -framework AppKit -o $t && ./$t; echo "RC $? $t"; done
exit 0
