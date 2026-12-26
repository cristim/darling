#!/bin/bash
sw_vers
for t in font_registry coregraphics-parser-font; do clang -Wall $t.c -framework ApplicationServices -o $t && perl -e "alarm 40; exec @ARGV" ./$t; echo "RC $t $?"; done
exit 0
