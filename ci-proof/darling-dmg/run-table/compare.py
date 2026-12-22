# compare.py <walk output> <7z tree>: every file the library lists must exist in 7z's tree with the same bytes.
import hashlib, os, sys
listing, tree = sys.argv[1:3]
other = {}
for root, dirs, names in os.walk(tree):
    for n in names + [d for d in dirs if os.path.islink(os.path.join(root, d))]:
        p = os.path.join(root, n)
        if os.path.islink(p):
            data = os.fsencode(os.readlink(p))
        else:
            with open(p, 'rb') as f:
                data = f.read()
        other[os.path.relpath(p, tree)] = hashlib.sha256(data).hexdigest()
# 7z puts everything under a directory named after the volume
tops = {p.split('/')[0] for p in other}
if len(tops) == 1:
    other = {p.split('/', 1)[1]: h for p, h in other.items() if '/' in p}
mine = {}
for line in open(listing, encoding='utf-8', errors='surrogateescape'):
    kind, h, path = line.rstrip('\n').split('\t', 2)
    mine[path] = (kind, h)
missing = [p for p in mine if p not in other]
# 7z writes an absolute symbolic link below the directory it extracts into. That one difference, a link in both
# readers with exactly that directory in front of the target, is the same link.
root = os.path.abspath(os.path.join(tree, *([next(iter(tops))] if len(tops) == 1 else [])))
def same(p, kind, h):
    q = os.path.join(root, p)
    if other[p] == h:
        return True
    if kind != 'l' or not os.path.islink(q):
        return False
    target = os.readlink(q)
    for prefix in (os.path.abspath(tree), root):
        if target.startswith(prefix + '/') and hashlib.sha256(os.fsencode(target[len(prefix):])).hexdigest() == h:
            print('SAME absolute link %r: 7z put its output directory in front of %r' % (p, target[len(prefix):]))
            return True
    return False
differ = [p for p, (k, h) in mine.items() if p in other and not same(p, k, h)]
extra = [p for p in other if p not in mine]
unexplained = [p for p in extra if not any(x in p for x in ('rsrc', 'Private', '.journal', '.HFS+', '._'))]
print('library %d, 7z %d, same %d' % (len(mine), len(other), len(mine) - len(missing) - len(differ)))
for label, l in (('only in library', missing), ('different', differ), ('only in 7z', extra)):
    print(label, len(l), l[:20])
sys.exit(1 if missing or differ or unexplained else 0)
