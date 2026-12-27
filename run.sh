for t in uifoundation_layoutmanager_attachment_flipped uifoundation_layoutmanager_show_attachment_cell; do clang -w $t.m -framework Cocoa -o f && ./f; echo "RC $t $?"; done
clang -w -fobjc-arc deco.m -framework Cocoa -o f && ./f; echo "RC $?"
exit 0
