#!/bin/bash
sw_vers -productVersion; clang -w -fno-objc-arc probes/rtf.m -o t -framework AppKit -framework Foundation 2> e || { echo NOT COMPILED; grep -oE 'rtf\.m:[0-9]+:[0-9]+: error' e; }
time perl -e 'alarm shift; exec @ARGV' 300 ./t | cat -v; echo "exit ${PIPESTATUS[0]}"
echo '##### textutil test'; bash probes/textutil.sh
printf 'x\n' > a.txt; for a in "-convert txt -bogus -stdout a.txt" "-bogus -convert txt -stdout a.txt" "-convert txt -title" "-convert txt -font Nosuchfont -stdout a.txt" "-convert rtf -font Nosuchfont -stdout a.txt" "-convert txt -encoding 437 -stdout a.txt" "-convert txt -encoding 4abc -stdout a.txt" "-info a.txt -output"; do echo "\$ $a"; textutil $a 2>&1 | head -4; echo "exit ${PIPESTATUS[0]}"; done
cp test2.rtfd . 2>/dev/null; textutil -convert rtfd -output r.rtfd a.txt; ln -s r.rtfd l.rtfd; ln -s a.txt l.txt; for f in l.rtfd l.txt; do echo "\$ $f"; textutil -convert txt -stdout $f; echo "exit $?"; done; textutil -convert rtfd -output no/x.rtfd a.txt; echo "exit $?"; : > empty.txt; textutil -info empty.txt; textutil -convert txt -stdout empty.txt; echo "exit $?"
