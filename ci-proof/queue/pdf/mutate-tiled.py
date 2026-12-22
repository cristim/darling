import sys
d, name = sys.argv[1], sys.argv[2]
old, new = {
    'grid-at-clip': ('rect.origin.x + (first + column) * width', 'CGRectGetMinX(clip) + column * width'),
    'antialias': ('O2ContextSetAntialiasingQuality((O2ContextRef) c, 1);', ';'),
    'no-restore': ('    CGContextRestoreGState(c);\n}', '}'),
    'one-short': ('column < (long) columns;', 'column < (long) columns - 1;'),
    'no-cap': ('if (columns * rows <= maxTiles)', 'if (1)'),
    'no-repeat': ('O2ContextSetRepeatedImage((O2ContextRef) c, (O2ImageRef) image);', ';'),
    'small-cap': ('1 << 22', '1 << 20'),
    'no-pool': ('@autoreleasepool {', '{'),
    'no-standardize': ('rect = CGRectStandardize(rect);', ';'),
}[name]
f = d + '/CGContext.m'
s = open(f).read()
i = s.index('void CGContextDrawTiledImage(')
assert old in s[i:], name
open(f, 'w').write(s[:i] + s[i:].replace(old, new, 1))
