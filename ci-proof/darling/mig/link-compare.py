# Committed link test against the base cmake/ (must fail), against the fixed one (must pass), and identical
# recorded arguments of base and fixed in a path without spaces.
import importlib.util, os, subprocess, sys, tempfile
repo, out = sys.argv[1], sys.argv[2]
test = repo + '/tests/cmake-link-paths.py'
spec = importlib.util.spec_from_file_location('t', test)
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
def run(root):
    return subprocess.run([sys.executable, test, root], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, universal_newlines=True)
with tempfile.TemporaryDirectory(dir=out) as tmp:
    assert ' ' not in tmp
    base = tmp + '/baseroot'; os.makedirs(base + '/cmake')
    names = subprocess.check_output(['git', '-C', repo, 'ls-tree', '-r', '--name-only', '34d532058', 'cmake'], universal_newlines=True).split()
    for name in names:
        os.makedirs(os.path.dirname(base + '/' + name), exist_ok=True)
        with open(base + '/' + name, 'wb') as f:
            subprocess.run(['git', '-C', repo, 'show', '34d532058:' + name], stdout=f, check=True)
    for generator in ('Unix Makefiles', 'Ninja'):
        results = []
        for label, root in (('base', base), ('fixed', repo)):
            src = tmp + '/' + label + generator.split()[0]
            results.append(sorted([a.replace(src, '@SRC@') for a in c] for c in t.record(root + '/cmake', src, generator)))
        if results[0] != results[1]:
            sys.exit('UNEXPECTED: differs without spaces: %r' % [(a, b) for a, b in zip(*results) if a != b][:2])
        print('identical without spaces, %s: %d commands, %d arguments' % (generator, len(results[0]), sum(map(len, results[0]))))
    for label, root, want in (('base', base, 1), ('fixed', repo, 0)):
        r = run(root)
        print('--- test on %s, exit %d' % (label, r.returncode)); print(r.stdout[-1200:])
        if r.returncode != want or (want and 'split arguments' not in r.stdout):
            sys.exit('UNEXPECTED on ' + label)
