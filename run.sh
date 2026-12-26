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
  if [ "$1" = scope ]; then
    for x in f d g u s p; do echo "XTGetScopeForFont $x $T 0"; echo "XTGetScopeForFont $x Helvetica 0"; echo "XTGetScopeForFont ${x}o Helvetica 0"; echo "XTGetScopeForFont $x $T 1"; done
  elif [ "$1" = props ]; then
    for x in f d g u s p; do for a in $x ${x}k ${x}K ${x}o ${x}ko; do echo "XTCopyPropertiesForFont $a Helvetica 0"; echo "XTCopyPropertiesForFont $a $T 1"; done; done
  elif [ "$1" = parser ]; then
    for x in f d g u s p; do for a in $x ${x}o; do echo "FPFontGetProtectionInfo $a Helvetica 0"; echo "FPFontGetProtectionInfo $a $T 0"; done; done
  else
    for x in f d g u s p; do echo "XTGetScopeForFont $x $T 2"; done; for x in f d g u s p; do echo "XTGetScopeForFont $x $T 3"; done
  fi
}
[ "$1" = scope ] && perl one.pl kXTFontPropertyEnabled kXTFontPropertyFamilyName
N=5; [ "$1" = persistent ] && N=1
list $1 | xargs -P $N -L 1 perl one.pl > all.txt & w=$!
( sleep 70; kill -9 $w; pkill -9 -x p ) 2>/dev/null & k=$!
wait $w 2>/dev/null; kill $k 2>/dev/null
sed "s#$PWD/##g" all.txt | sort
echo done
exit 0
