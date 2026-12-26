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
list() {
  case $1 in
  props) for x in Uk0 Uk1 Uk2 Uk3 Uk4 Uk5 Uk6 Uk7 Uk61 uk61 Wk61 Ue61 Uf61 Ux61 Uz61 Um61; do echo "XTCopyPropertiesForFont $x Helvetica 0 0"; for w in 0 1 2 3; do echo "XTCopyPropertiesForFont $x $T $w 0"; done; done; for w in 1 2 3; do echo "XTCopyPropertiesForFont Uk61 $T $w 1"; done;;
  register) for m in 0 3 4 5 6 7 8 9 G H I J K; do echo "XTRegisterFonts2 a${m}0oo $T 0 0"; echo "XTRegisterFont2 u${m}0o $T 0 0"; done; for m in 1 2 4 6; do echo "XTRegisterFonts2 a${m}doo $T 0 0"; echo "XTRegisterFont2 u${m}do $T 0 0"; done;;
  disable) for m in 1 2 3 4 5 6 7 G; do for x in A${m}0 A${m}0oo a${m}0oo; do echo "XTDisableFonts $x $T 2 0"; done; done;;
  enable) for m in 1 2 3 4 5 6 7 G; do for x in A${m}0 A${m}0oo a${m}0oo; do echo "XTEnableFonts $x $T 2 1"; done; done;;
  esac
}
N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 70; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
