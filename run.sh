#!/bin/bash
sw_vers
cd probes/gray
echo "##### drawing on macOS"
clang -framework CoreGraphics tests/coregraphics-image-2-4-bit-gray.c -o ../../gray || echo NOT COMPILED
../../gray; echo "exit $?"
echo "##### readers"
sh tests/onyx2d-image-small-gray-readers.sh 2>&1 | tail -15
cp Onyx2D/O2Image.m orig.m
mutate() {
    cp orig.m Onyx2D/O2Image.m
    perl -0pi -e "$1" Onyx2D/O2Image.m
    cmp -s orig.m Onyx2D/O2Image.m && { echo "mutation did not apply: $1"; return; }
    if sh tests/onyx2d-image-small-gray-readers.sh >/dev/null 2>&1; then echo "SURVIVED: $1"; else echo "caught: $1"; fi
}
mutate 's/ \|\| byte >= self->_bytesPerRow//'
mutate 's/column >= \(NSInteger\) self->_width \|\| //'
mutate 's/8 - bits - column \* bits % 8/column * bits % 8/'
mutate 's/row != NULL && i < length && \(gray = smallGrayAtColumn\(self, row, x \+ i\)\) >= 0; i\+\+\)\n        alpha/i < length && (gray = smallGrayAtColumn(self, row, x + i)) >= 0; i++)\n        alpha/'
