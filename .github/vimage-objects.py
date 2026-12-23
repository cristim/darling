"""vimage-objects.py LOG TEST.c...: diagnostics of the vImage objects in a ninja log, and a syntax check of the tests with vImage's own flags."""
import json, pathlib, re, shlex, subprocess, sys
D = re.compile(r': (warning|(?:fatal )?error): ')
log = open(sys.argv[1], errors='replace').read()
found = sorted({l for l in log.splitlines() if D.search(l) and '/Accelerate/' in l})
bad = any(D.search(l)[1] != 'warning' for l in found) or 'ninja: build stopped' in log or 'FAILED:' in log
print(f'RESULT objects: {"FAIL" if bad else "ok"}, {len(found)} diagnostics')
print('\n'.join(found))
entry = next(e for e in json.load(open('build/compile_commands.json')) if e['file'].endswith('/Accelerate/vImage/src/vImageLegacy.c'))
args, drop = [], False
for a in shlex.split(entry['command']):
    if drop: drop = False
    elif a in ('-o', '-MF', '-MT', '-MQ'): drop = True
    elif a not in ('-c', '-MD', '-MMD', entry['file']): args.append(a)
for test in sys.argv[2:]:
    p = subprocess.run(args + ['-fsyntax-only', str(pathlib.Path(__file__).resolve().parents[1] / test)], cwd=entry['directory'], capture_output=True, text=True)
    lines = [l for l in p.stderr.splitlines() if D.search(l)]
    print(f'RESULT {test}: {"FAIL" if p.returncode else "ok"}, {len(lines)} diagnostics')
    print('\n'.join(lines[:20]))
    bad |= p.returncode != 0
sys.exit(bad)
