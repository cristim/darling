"""objcheck.py BASE_LOG NEW_LOG: compare the diagnostics of the objects that ninja rebuilt for the change."""
import re, sys, collections as C
B = re.compile(r'^\[\d+/\d+\] (.*)$'); D = re.compile(r': (?:warning|error|fatal error): ')
def load(p):
    out, cur = {}, None
    for l in open(p, errors='replace'):
        l = re.sub(r'\x1b\[[0-9;]*[A-Za-z]', '', l.rstrip('\n'))
        m = B.match(l)
        if m: cur = m[1].split()[-1]; out[cur] = C.Counter()
        elif cur and D.search(l): out[cur][re.sub(r':\d+:\d+:', ':', l)] += 1
    return out
a, b = load(sys.argv[1]), load(sys.argv[2])
objs = [o for o in b if o.endswith('.o')]
x = sum((a.get(o, C.Counter()) for o in objs), C.Counter()); y = sum((b[o] for o in objs), C.Counter())
n = lambda c, p: sum(v for k, v in c.items() if re.search(p, k))
T = r'not found \(return type|may not respond to'; E = r': (fatal )?error: '
print(f'RESULT objects rebuilt {len(objs)}, not in the base log {sum(o not in a for o in objs)}')
for name, p in (('errors', E), ('warnings', ': warning: '), ('unknown method', T)): print(f'RESULT {name}: {n(x, p)} -> {n(y, p)}')
for t, c in (('NEW', y - x), ('GONE', x - y)):
    for k, v in sorted(c.items()): print(t, v, k)
for k, v in sorted(y.items()):
    if re.search(T, k): print('LEFT', v, k)
sys.exit(bool(n(y - x, E)) or not objs)
