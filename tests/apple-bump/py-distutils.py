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
def main():
    from distutils import sysconfig, version
    from distutils.core import setup, Extension
    from distutils.util import get_platform
    assert version.LooseVersion('2.7.18') > version.LooseVersion('2.7.16')
    assert sysconfig.get_python_version() == '2.7', sysconfig.get_python_version()
    return 'platform %s include %s' % (get_platform(), sysconfig.get_python_inc())
run(main)
