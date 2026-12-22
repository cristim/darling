#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Generate the HDR reference vectors in tests/vectors-hdr with the astcenc 5.7.1
release binary used as a black box (compress synthetic HDR images, decompress again).

Usage: gen_hdr_vectors.py ASTCENC OUTDIR SCRATCHDIR

For every footprint, profile (-ch: HDR RGB with LDR alpha, -cH: HDR RGBA) and quality
preset it writes NAME.astc (the compressed file as astcenc wrote it) and NAME.f16
(width*height*4 little-endian IEEE half floats, astcenc's -dh decompression), and lists
the astcenc arguments in vectors.tsv. The image of a footprint is 8x8 blocks of that
footprint; block (cx, cy) holds pattern cy*8+cx, so every .astc block covers whole
pattern cells. Inputs are written as OpenEXR (half, uncompressed); when astcenc rejects
that, as KTX1 RGBA16F. Both writers are ours, no third-party image code is used.
The commands and the astcenc output are printed so a failing CI log explains itself.
"""
import os
import struct
import subprocess
import sys

CELLS = 8
FOOTPRINTS = ['4x4', '6x6', '8x8', '10x8', '12x12']
PROFILES = [('rgb', '-ch'), ('rgba', '-cH')]
PRESETS = ['-exhaustive', '-medium']


class Lcg:
    def __init__(self, seed):
        self.s = seed & 0xFFFFFFFF

    def next(self):
        self.s = (self.s * 1664525 + 1013904223) & 0xFFFFFFFF
        return (self.s >> 8) / float(1 << 24)


def half_bits(v):
    return struct.unpack('<H', struct.pack('<e', max(-65504.0, min(65504.0, v))))[0]


def pattern(p, x, y, w, h, rng):
    """RGBA of texel (x, y) of a w*h cell, pattern number p (0..63)."""
    u = x / max(1, w - 1)
    v = y / max(1, h - 1)
    fam, k = p // 8, p % 8
    scale = [0.5, 1.0, 4.0, 60.0, 1000.0, 20000.0, 65504.0, 0.01][k]
    if fam == 0:                      # grey ramps, small to full range (modes 2, 3)
        g = scale * u
        return (g, g, g, 1.0)
    if fam == 1:                      # grey two-level steps
        g = scale if (x + 2 * y) % 5 < 2 else scale * 0.03
        return (g, g, g, 1.0)
    if fam == 2:                      # colour ramps, red, green or blue dominant (mode 7, 11)
        c = [u, 0.5 * u + 0.2 * v, 0.1 + 0.3 * v]
        m = k % 3
        c[0], c[m] = c[m], c[0]
        return (scale * c[0], scale * c[1], scale * c[2], 1.0)
    if fam == 3:                      # noise, log distributed, per texel colour
        return tuple(scale * 10 ** (-3 * rng.next()) for _ in range(3)) + (1.0,)
    if fam == 4:                      # noise on top of one HDR colour, alpha varies (modes 14, 15)
        b = [(1.0, 0.2, 0.05), (0.1, 1.0, 0.3), (0.05, 0.3, 1.0), (1.0, 1.0, 0.2)][k % 4]
        n = 0.5 + rng.next()
        return (scale * b[0] * n, scale * b[1] * n, scale * b[2] * n, u * (0.2 + 0.8 * (k < 4)))
    if fam == 5:                      # half LDR, half HDR, partitions of mixed class
        if u < 0.5:
            return (0.2 + 0.6 * v, 0.5 * u + 0.1, 0.3, 1.0 if k < 4 else v)
        return (scale * (0.3 + 0.7 * v), scale * 0.1 * u, scale * 0.6, 1.0 if k < 4 else v)
    if fam == 6:                      # extremes: zero, 65504, tiny values, alternating
        t = [(0, 0, 0), (65504, 65504, 65504), (65504, 0, 0), (0, 65504, 65504),
             (6e-5, 3e-5, 1e-5), (65504, 1.0, 0.001), (1e-3, 1e-3, 65504), (3.0, 0.25, 700.0)][k]
        if k == 7:                    # constant non-zero colour: astcenc writes an HDR void-extent
            return (t[0], t[1], t[2], 1.0)
        a = t if (x + y) % 2 == 0 else tuple(c * 0.5 for c in t)
        return (a[0], a[1], a[2], 1.0)
    # fam 7: negative values and alpha edge cases
    if k < 4:
        s = -1.0 if (x + y) % 3 == 0 else 1.0
        return (s * scale * u, scale * v, s * 0.5 * scale, 1.0)
    if k == 7:                        # constant colour with a constant alpha below 1
        return (1500.0, 0.01, 9.0, 0.25)
    return (scale * u, scale * (1 - u), scale * 0.5, 0.0 if (x // 2 + y // 2) % 2 else 1.0)


def make_image(bw, bh):
    w, h = bw * CELLS, bh * CELLS
    rng = Lcg(12345 + bw * 31 + bh)
    px = [None] * (w * h)
    for cy in range(CELLS):
        for cx in range(CELLS):
            p = cy * CELLS + cx
            for y in range(bh):
                for x in range(bw):
                    px[(cy * bh + y) * w + cx * bw + x] = pattern(p, x, y, bw, bh, rng)
    return w, h, px


def write_exr(path, w, h, px):
    def attr(name, typ, val):
        return name.encode() + b'\0' + typ.encode() + b'\0' + struct.pack('<i', len(val)) + val
    chans = b''
    for c in 'ABGR':
        chans += c.encode() + b'\0' + struct.pack('<iBBBBii', 1, 0, 0, 0, 0, 1, 1)
    chans += b'\0'
    box = struct.pack('<iiii', 0, 0, w - 1, h - 1)
    hdr = (attr('channels', 'chlist', chans) + attr('compression', 'compression', b'\0') +
           attr('dataWindow', 'box2i', box) + attr('displayWindow', 'box2i', box) +
           attr('lineOrder', 'lineOrder', b'\0') + attr('pixelAspectRatio', 'float', struct.pack('<f', 1.0)) +
           attr('screenWindowCenter', 'v2f', struct.pack('<ff', 0, 0)) +
           attr('screenWindowWidth', 'float', struct.pack('<f', 1.0)) + b'\0')
    start = 8 + len(hdr) + 8 * h
    lines = []
    for y in range(h):
        row = px[y * w:(y + 1) * w]
        data = b''.join(struct.pack('<%dH' % w, *[half_bits(p[i]) for p in row]) for i in (3, 2, 1, 0))
        lines.append(struct.pack('<ii', y, len(data)) + data)
    offs, o = [], start
    for ln in lines:
        offs.append(o)
        o += len(ln)
    with open(path, 'wb') as f:
        f.write(b'\x76\x2f\x31\x01' + struct.pack('<i', 2) + hdr + struct.pack('<%dQ' % h, *offs) + b''.join(lines))


def write_ktx(path, w, h, px):
    data = b''.join(struct.pack('<4H', *[half_bits(c) for c in p]) for p in px)
    hdr = b'\xabKTX 11\xbb\r\n\x1a\n' + struct.pack('<13I', 0x04030201, 0x140B, 8, 0x1908, 0x881A, 0x1908,
                                                   w, h, 0, 0, 1, 1, 0)
    with open(path, 'wb') as f:
        f.write(hdr + struct.pack('<I', len(data)) + data)


def read_ktx_f16(path, w, h):
    d = open(path, 'rb').read()
    (end, gltype, tsize, glfmt, ifmt, bfmt, kw, kh, kd, na, nf, nm, kv) = struct.unpack('<13I', d[12:64])
    print('  ktx out: endian=%08x type=%04x format=%04x %dx%d kv=%d' % (end, gltype, glfmt, kw, kh, kv))
    if end != 0x04030201 or (kw, kh) != (w, h) or glfmt != 0x1908:
        raise SystemExit('unexpected KTX output header')
    off = 64 + kv + 4
    n = w * h * 4
    if gltype == 0x140B:
        return d[off:off + 2 * n]
    if gltype == 0x1406:
        fl = struct.unpack('<%df' % n, d[off:off + 4 * n])
        return struct.pack('<%dH' % n, *[half_bits(v) for v in fl])
    raise SystemExit('unexpected KTX data type %04x' % gltype)


def run(cmd):
    print('+ ' + ' '.join(cmd), flush=True)
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    print(r.stdout.strip()[-600:], flush=True)
    return r.returncode


def main():
    astcenc, outdir, scratch = sys.argv[1:4]
    os.makedirs(outdir, exist_ok=True)
    os.makedirs(scratch, exist_ok=True)
    rows = []
    for fp in FOOTPRINTS:
        bw, bh = map(int, fp.split('x'))
        w, h, px = make_image(bw, bh)
        src = os.path.join(scratch, 'img_%s.exr' % fp)
        write_exr(src, w, h, px)
        for pname, pflag in PROFILES:
            for q in PRESETS:
                name = 'hdr_%s_%s_%s' % (fp, pname, q[1:])
                astc = os.path.join(outdir, name + '.astc')
                if run([astcenc, pflag, src, astc, fp, q, '-silent']) != 0:
                    print('EXR input refused, retrying with KTX')
                    src = os.path.join(scratch, 'img_%s.ktx' % fp)
                    write_ktx(src, w, h, px)
                    if run([astcenc, pflag, src, astc, fp, q, '-silent']) != 0:
                        raise SystemExit('astcenc compression failed')
                ktx = os.path.join(scratch, name + '.ktx')
                if run([astcenc, '-dh', astc, ktx, '-silent']) != 0:
                    raise SystemExit('astcenc decompression failed')
                with open(os.path.join(outdir, name + '.f16'), 'wb') as f:
                    f.write(read_ktx_f16(ktx, w, h))
                rows.append((name, fp, w, h, pflag, q))
    with open(os.path.join(outdir, 'vectors.tsv'), 'w') as f:
        f.write('name\tfootprint\twidth\theight\tprofile\tpreset\n')
        for r in rows:
            f.write('\t'.join(map(str, r)) + '\n')
    print('wrote %d vectors' % len(rows))


if __name__ == '__main__':
    main()
