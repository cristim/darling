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
import tempfile
def main():
    try:
        import xattr
    except ImportError as e:
        done('SKIP', 'no xattr module: %s' % e)
    f = tempfile.NamedTemporaryFile()
    x = xattr.xattr(f.name)
    x['org.darlinghq.batch'] = b'value\x00\x01'
    assert x['org.darlinghq.batch'] == b'value\x00\x01', repr(x['org.darlinghq.batch'])
    assert u'org.darlinghq.batch' in list(x.keys()), repr(list(x.keys()))
    del x['org.darlinghq.batch']
    assert u'org.darlinghq.batch' not in list(x.keys()), 'not removed'
    return 'set, get, list, remove'
run(main)
