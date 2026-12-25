# exit 0 pass, 1 fail, 77 skipped (not a pass)
import sys, traceback
def done(verdict, reason=''):
    sys.stdout.write('RESULT %s %s\n' % (verdict, reason))
    sys.stdout.flush()
    sys.exit({'PASS': 0, 'SKIP': 77}.get(verdict, 1))
def run(main):
    try:
        done('PASS', main() or '')
    except SystemExit:
        raise
    except BaseException as e:
        traceback.print_exc()
        done('FAIL', ('%s: %s' % (type(e).__name__, e)).replace('\n', ' ')[:300])
import os
def main():
    d = [p for p in sys.path if p.endswith('lib-dynload')]
    assert d, 'no lib-dynload on sys.path'
    names = sorted(f[:-3] for f in os.listdir(d[0]) if f.endswith('.so'))
    if '_sqlite3' in names and '_sqlite' in names:
        names.remove('_sqlite')  # the nightly's misnamed file, which an overlay does not delete
    assert len(names) > 20, 'only %d modules in %s' % (len(names), d[0])
    bad = []
    for n in names:
        sys.stdout.write('import %s\n' % n)
        sys.stdout.flush()
        try:
            __import__(n)
        except Exception as e:
            bad.append('%s (%s)' % (n, e))
    assert not bad, '%d of %d: %s' % (len(bad), len(names), '; '.join(bad))
    return '%d modules' % len(names)
run(main)
