# plist.py <image> <outdir>: writes each blkx <data> text as it stands, and prints "file length-it-should-decode-to".
import base64, re, struct, sys
image, out = sys.argv[1:3]
with open(image, 'rb') as f:
    f.seek(-512, 2)
    koly = f.read(512)
    assert koly[:4] == b'koly'
    off, length = struct.unpack('>QQ', koly[216:232])
    assert length < 4 << 20
    f.seek(off)
    xml = f.read(length)
for i, m in enumerate(re.finditer(rb'<data>(.*?)</data>', xml, re.S)):
    full = base64.b64decode(b''.join(m.group(1).split()))
    if full[:4] == b'mish':
        name = '%s/blkx%d' % (out, i)
        open(name, 'wb').write(m.group(1))
        print(name, len(full))
