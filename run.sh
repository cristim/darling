#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework Foundation -o p || exit 1
{
for k in null string empty-string array-en array-ja array-hello empty-array mutable-array set dict number locale; do for l in en ja; do echo "third Helvetica $l $k"; done; echo "third HiraginoSans-W3 ja $k"; echo "third Helvetica none $k"; done
for i in -1 0 1 2 3 4 5 6 7 8 16 32; do echo "kind en x $i"; echo "kind ja x $i"; done
echo "langs en,en-US,fr,de,es,it,pt,nl,sv,pl,cs,tr,vi,ru,uk,bg,el,he,ar,fa,ur,ja,ko,zh-Hans,zh-Hant,zh,th,hi,bn,ta,te,kn,ml,gu,pa,or,si,km,lo,my,ka,hy,am,bo,mn,xx,,Latn,Hira x x"
for f in system,Helvetica HiraginoSans-W3,Symbol ZapfDingbatsITC,AppleColorEmoji GeezaPro,Webdings Menlo-Regular,Thonburi; do echo "fonts $f x x"; done
echo "avail x x x"; echo "nullfont x x x"
} | xargs -P 6 -L 1 sh -c 'perl -e "alarm 40; exec @ARGV" ./p "$@" </dev/null 2>/dev/null || echo "RC $* $?"' _
echo done
