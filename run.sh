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
case $1 in f|c|l) clang -fobjc-arc sort.m -framework CoreText -framework Foundation -o s && ./s $1 2>&1 | head -300; echo "RC ${PIPESTATUS[0]}"; ls -t ~/Library/Logs/DiagnosticReports/s-* 2>/dev/null | head -1; exit 0;; esac
list() { for f in $T $PWD/bad.ttf $PWD/text.ttf Helvetica; do for x in a0ooo a0oooo a0o0o a0oo0o aDooo aDoooo aB ooa0 a0ooB 0a0oo azooo A0ooo A0oooo; do echo "$V1 $x $f"; done; done; }
N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 110; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
