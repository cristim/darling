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
  scope) for w in 0 1 2 3; do for x in u U W; do echo "XTGetScopeForFont $x $T $w 0"; done; done; for x in u U W; do echo "XTGetScopeForFont $x Helvetica 0 0"; echo "XTGetScopeForFont $x Menlo-Bold 0 0"; done; echo "XTGetScopeForFont U $T 1 1"; echo "XTGetScopeForFont U $T 2 1";;
  props) for x in Uk Ue Uf Ux Uz Um U0 Uk6 uk Wk; do echo "XTCopyPropertiesForFont $x Helvetica 0 0"; echo "XTCopyPropertiesForFont $x Menlo-Bold 0 0"; for w in 0 1 2 3; do echo "XTCopyPropertiesForFont $x $T $w 0"; done; done; for w in 1 2 3; do echo "XTCopyPropertiesForFont Uk $T $w 1"; done;;
  enable) for f in XTDisableFonts XTEnableFonts; do for w in 1 2; do for x in A a A0o Ao AB U; do d=0; [ $f = XTEnableFonts ] && d=1; echo "$f $x $T $w $d"; done; done; done;;
  register) for f in XTRegisterFonts2; do for x in a10 a1o a2o a10o a11o a20o a100o a10B a1B a2B A10o; do echo "$f $x $T 0 0"; done; done; for x in u10 u1o u2o u10o u11o u100o u1B U10o; do echo "XTRegisterFont2 $x $T 0 0"; done;;
  install) for x in a a0 a0o a00o a1o a2o a10o ao aB a0B; do echo "XTInstallFonts2 $x $T 0 0"; done; for x in a A ao a0 a0o a2o aB; do echo "XTRemoveFonts $x $T 2 0"; done;;
  restore) for x in 0 o 0o 00o B 0B 1o 10o; do echo "XTRestoreDefaultFonts2 $x $T 2 0"; done;;
  esac
}
N=1; case $1 in scope|props) N=1;; esac
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 70; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt 
echo done
exit 0
