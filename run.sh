#!/bin/bash
# run.sh <part>; every call has 4 s and is then killed, the whole part has 70 s, and the output is printed whatever happens
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework CoreGraphics -framework Foundation -o p || exit 1
cat > one.pl <<'P'
my $o = "out.$$"; my $p = fork; if (!$p) { open STDOUT, ">$o"; open STDERR, ">/dev/null"; open STDIN, "</dev/null"; exec "./p", @ARGV; }
$SIG{ALRM} = sub { kill 9, $p; open F, ">>$o"; print F "HUNG @ARGV\n"; close F; }; alarm 4; waitpid $p, 0; open F, $o; local $/; my $t = <F>; syswrite STDOUT, $t;
P
T=$PWD/Test.ttf
N1=CTFontCopyLocalizedNameByIDWithLanguages; L1=CTFontCopySampleLettersWithLanguages; V1=CTFontManagerValidateFonts; C1=CTFontManagerCompareFontDescriptors2; R1=CTFontDescriptorCopyDownloadableFontAttributesForRequests
head -c 60 $T > bad.ttf; echo hello > text.ttf
list() {
  case $1 in
  name) for f in HiraginoSans-W3 Helvetica; do for x in f1E f1J f2J f4J f4Jo f4E f4Eo f4F f4Fo f4Z f4Zo f4z f4zo f40o f0J f6J f9J fJ4 d4J d4Jo f1no; do echo "$N1 $x $f"; done; done;;
  letters) for f in Helvetica HiraginoSans-W3 $T; do for x in fE fJ fR fH fF fZ fz f0 f fEo fE1 fE3 fE9 f3E fE3o dE; do echo "$L1 $x $f"; done; done;;
  validate) for f in $T $PWD/bad.ttf $PWD/text.ttf Helvetica; do for x in a a0 ao aB a0o a0B a1 a1o a1B aoo a0oo u uo u0o A; do echo "$V1 $x $f"; done; done;;
  compare) for f in Helvetica Menlo-Bold $T; do for x in de ed dd de0 de1 de2 de3 de4 des d0 deo; do echo "$C1 $x $f"; done; done; for x in q qo q0 q0o qB q0B A Ao z zo aB; do echo "$R1 $x Helvetica"; echo "$R1 $x Osaka"; done;;
  esac
}
N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 70; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
