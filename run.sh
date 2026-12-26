#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe_font_priority.m -framework CoreText -framework Foundation -o p1 || exit 1
clang -Wall -fobjc-arc probe.m -framework AppKit -framework CoreText -o p || exit 1
t() { ./p "$@" 2>&1 </dev/null; rc=$?; [ $rc = 0 ] || echo "RC $* -> $rc"; }
echo "== collection"; ./p1
echo "== prio"; t prio
echo "== registered: none, process, user, session"
for s in -1 1 2 3; do t reg "$PWD/Test.ttf" $s; done
echo "== installed in ~/Library/Fonts"; mkdir -p ~/Library/Fonts; cp Test.ttf ~/Library/Fonts/DarlingProbe.ttf; sleep 5; t reg ~/Library/Fonts/DarlingProbe.ttf -1
mv ~/Library/Fonts/DarlingProbe.ttf ./moved.ttf
echo "== installed in /Library/Fonts"; sudo cp Test.ttf /Library/Fonts/DarlingProbe.ttf; sleep 5; t reg /Library/Fonts/DarlingProbe.ttf -1
echo "== height"; t height
echo "== sample"
for n in 2 3; do
  for f in system Helvetica HiraginoSans-W3 Symbol ZapfDingbats AppleColorEmoji Menlo-Regular GeezaPro Webdings; do
    for l in en ja ar ru en,ja ja,en xx empty none; do t sample $n $f $l; done
  done
done
echo "== lang"
for l in en en-US ja ar ru ko zh-Hans zh-Hant el he th hi fr de xx "" none; do t lang "$l"; done
echo done
