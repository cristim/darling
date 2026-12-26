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
F=$HOME/Library/Fonts/UserTest.ttf
list() {
  case $1 in
  scope) for w in 1 2 3; do echo "XTGetScopeForFont U $T $w 0 1500"; done
    for w in 2 3; do for m in 1 2 4 6 7; do echo "XTCopyPropertiesForFont Uk$m $T $w 0 1500"; done; done;;
  disabled) for w in 1 2 3; do for m in 1 2 4 10 11 21 61 71; do echo "XTCopyPropertiesForFont Uk$m $T $w 1 1500"; done; done;;
  user) mkdir -p $HOME/Library/Fonts; cp $T $F; sleep 3
    echo "XTGetScopeForFont U $F 0 0"; for m in 1 2 4 6 61; do echo "XTCopyPropertiesForFont Uk$m $F 0 0"; done
    for x in A A2 A6 a a6; do echo "XTDisableFonts $x $F 0 0"; echo "XTCopyPropertiesForFont Uk6 $F 0 0"; echo "XTCopyPropertiesForFont Uk61 $F 0 0"; echo "XTEnableFonts $x $F 0 0"; echo "XTCopyPropertiesForFont Uk6 $F 0 0"; done;;
  esac
}
N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 70; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
