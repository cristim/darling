# usage: ubsan-leaks.py <build> <tree> [master's report file]: runs the sanitizer build with leak detection and
# prints UndefinedBehaviorSanitizer and LeakSanitizer reports, marking those master has too. New undefined
# behaviour fails; leaks are only shown.
import os, re, subprocess, sys
build, tree = sys.argv[1:3]
env = dict(os.environ, ASAN_OPTIONS='detect_leaks=1')
r = subprocess.run(['ctest', '--test-dir', build, '-V', '--timeout', '300'], capture_output=True, text=True, env=env)
found = set()
for line in r.stdout.splitlines():
    m = re.match(r'(\d+): (.*)', line)
    if not m:
        continue
    text = m.group(2).replace(tree + '/', '')
    if 'runtime error:' in text:
        where, what = text.split('runtime error:', 1)
        found.add('UBSan ' + where.split(':')[0] + ':' + re.sub(r'0x[0-9a-f]+', 'ADDR', what))
    elif 'SUMMARY: AddressSanitizer' in text and 'leaked' in text:
        found.add('leak ' + text.split('SUMMARY: AddressSanitizer:')[1].strip())
    elif re.match(r'\s+#[1-3] .* in .* src/', text):
        found.add('frame ' + re.sub(r'^\s+#\d+ 0x[0-9a-f]+ in |:\d+(:\d+)?$', '', text))
if len(sys.argv) < 4:
    print('\n'.join(sorted(found)))
    sys.exit(0)
master = set(open(sys.argv[3]).read().splitlines())
new_ub = [f for f in found if f.startswith('UBSan') and f not in master]
for f in sorted(found):
    print(f, '[on master too]' if f in master else '[not seen on master]')
if not found:
    print('no UBSan or leak report')
sys.exit(1 if new_ub else 0)
