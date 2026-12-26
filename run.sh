#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework CoreGraphics -framework Foundation -o p || exit 1
T=$PWD/Test.ttf
# the two low bytes of fsType (OS/2, offset 8) are what a font says about embedding: copies with other values
python3 - "$T" <<'P'
import sys,struct
d=bytearray(open(sys.argv[1],'rb').read()); n=struct.unpack('>H',d[4:6])[0]
for i in range(n):
    t=d[12+16*i:28+16*i]
    if t[:4]==b'OS/2':
        o=struct.unpack('>I',t[8:12])[0]; print('fsType of the test font',struct.unpack('>H',d[o+8:o+10])[0])
        for v in (0,2,4,8,0x100,0x200):
            e=bytearray(d); e[o+8:o+10]=struct.pack('>H',v); open(f'fs{v}.ttf','wb').write(e)
P
( sleep 60; pkill -9 -x p ) 2>/dev/null &
for f in Helvetica Menlo-Regular HiraginoSans-W3 AppleColorEmoji $T; do for x in n x x1 xo xoo xooo; do perl -e 'alarm 5; exec @ARGV' ./p $x $f 2>/dev/null || echo "RC $x $f $?"; done; done
for v in 0 2 4 8 256 512; do for x in x xo; do ./p $x $PWD/fs$v.ttf 2>/dev/null || echo "RC $v"; done; done
echo done; exit 0
