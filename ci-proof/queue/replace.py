# replace.py <in> <out> <old> <new> [occurrence]: replace one occurrence; fail when there is none.
import sys
src, dst, old, new = sys.argv[1:5]
index = int(sys.argv[5]) if len(sys.argv) > 5 else 0
parts = open(src).read().split(old)
if len(parts) <= index + 1:
    sys.exit('replace.py: %r not found' % old)
open(dst, 'w').write(old.join(parts[:index + 1]) + new + old.join(parts[index + 1:]))
