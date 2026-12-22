# Writes a Rock Ridge image with a zisofs file "bad" (the reader refuses it) and a plain file "good".
import struct, sys
S = 2048
both16 = lambda v: struct.pack('<H', v) + struct.pack('>H', v)
both32 = lambda v: struct.pack('<I', v) + struct.pack('>I', v)
def susp(sig, body):
    return sig + bytes([len(body) + 4, 1]) + body
def record(name, block, size, flags=0, use=b''):
    r = bytes(2) + both32(block) + both32(size) + bytes([126, 1, 1, 0, 0, 0, 0, flags, 0, 0]) + both16(1) + bytes([len(name)]) + name
    r += bytes(1 - len(name) % 2) + use
    return bytes([len(r)]) + r[1:]
img = bytearray(24 * S)
def put(off, data):
    img[off:off + len(data)] = data
for sector, kind in ((16, 1), (17, 255)):
    put(sector * S, bytes([kind]) + b'CD001\x01')
put(16 * S + 40, b'FUSETEST'.ljust(32))
put(16 * S + 80, both32(24))
put(16 * S + 128, both16(S))
put(16 * S + 156, record(b'\0', 20, S, 2))
px = susp(b'PX', both32(0o100444))
put(20 * S, record(b'\0', 20, S, 2, susp(b'SP', b'\xbe\xef\0') + susp(b'PX', both32(0o40555)))
    + record(b'\1', 20, S, 2)
    + record(b'BAD;1', 22, 6, 0, susp(b'NM', b'\0bad') + px + susp(b'ZF', b'pz' + bytes(10)))
    + record(b'GOOD;1', 23, 6, 0, susp(b'NM', b'\0good') + px))
put(22 * S, b'zzzzzz')
put(23 * S, b'Hello\n')
open(sys.argv[1], 'wb').write(img)
