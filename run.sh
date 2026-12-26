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
M="Helvetica Helvetica-Bold Helvetica-Oblique Helvetica-Light HelveticaNeue Menlo-Regular Menlo-Bold Menlo-Italic AvenirNext-UltraLight AvenirNext-Heavy AvenirNext-Regular AvenirNextCondensed-Regular HiraginoSans-W3 HiraginoSans-W6 Zapfino"
list() {
  case $1 in
  validate) for f in $T $PWD/bad.ttf $PWD/text.ttf $PWD/none.ttf Helvetica; do for x in a0C a1C a2C axC A0C a0Cx a0C0 a0Cxx; do echo "$V1 $x $f"; done; done;;
  letters) for f in Helvetica HiraginoSans-W3 Menlo-Regular GeezaPro $T; do for x in f0E f0J f0R f0H f0Z f0z f1E f1J f1R f1 f2E f2R f9E; do echo "$L1 $x $f"; done; done;;
  compare) for a in $M; do for b in $M; do echo "$C1 de $a $b"; done; done;;
  name) for f in Helvetica HiraginoSans-W3 GeezaPro PingFangSC-Regular $T; do for i in 1 2 4; do for x in E J F R Z z 0; do echo "$N1 f$i${x}o $f"; done; done; done;;
  esac
}
N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 110; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
