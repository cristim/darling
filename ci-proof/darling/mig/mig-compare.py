# Runs the recorded mig project with the base and the fixed mig.cmake, in a path without spaces
# (arguments must be identical) and runs the committed test against the base (must fail).
import importlib.util, os, subprocess, sys, tempfile
repo, out = sys.argv[1], sys.argv[2]
spec = importlib.util.spec_from_file_location('t', repo + '/tests/cmake-mig-paths.py')
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
spaced = t.FLAGS
t.FLAGS = spaced.replace('first dir', 'first_dir').replace('from genex', 'from_genex')
assert t.FLAGS != spaced
with tempfile.TemporaryDirectory(dir=out) as tmp:
    base_root = os.path.join(tmp, 'baseroot'); os.makedirs(base_root + '/cmake')
    base = base_root + '/cmake/mig.cmake'
    with open(base, 'w') as f:
        subprocess.run(['git', '-C', repo, 'show', '34d532058:cmake/mig.cmake'], stdout=f, check=True)
    assert ' ' not in tmp
    for generator in ('Unix Makefiles', 'Ninja'):
        results = []
        for label, mig in (('base', base), ('fixed', repo + '/cmake/mig.cmake')):
            src = os.path.join(tmp, label + generator.split()[0])
            calls = t.record(mig, src, generator)
            results.append(sorted([['-MQ' if a == '-MT' else a.replace(src, '@SRC@') for a in c] for c in calls]))
            # the second build and the rebuild from the depfile, without spaces: an old fault or a new one?
            problems = t.check_depfiles(src)
            print('%s, %s, no spaces, depfile check: %s' % (generator, label, problems or 'ok'))
            if problems and label == 'fixed':
                sys.exit('UNEXPECTED: ' + repr(problems))
        if results[0] != results[1] or len(results[0]) != 4:
            sys.exit('DIFFERENT without spaces (%s):\n%r\n%r' % (generator, results[0], results[1]))
        print('identical without spaces, %s, 4 calls, %d arguments' % (generator, sum(map(len, results[0])) - 4))
    r = subprocess.run([sys.executable, repo + '/tests/cmake-mig-paths.py', base_root], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, universal_newlines=True)
    print('--- test on base mig.cmake, exit', r.returncode); print('\n'.join(l[:200] for l in r.stdout.splitlines()))
    if r.returncode == 0 or 'mig a.defs:' not in r.stdout:
        print('UNEXPECTED: base did not fail on the arguments'); unexpected = True
r = subprocess.run([sys.executable, repo + '/tests/cmake-mig-paths.py', repo])
print('--- test on fixed mig.cmake, exit', r.returncode)
sys.exit(r.returncode or ('unexpected' in globals() and 1))
