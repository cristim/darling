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
import ctypes
def main():
    c = ctypes.CDLL('/usr/lib/libSystem.B.dylib')
    assert c.strlen(b'darling') == 7, 'strlen'
    values = (ctypes.c_int * 5)(5, 1, 4, 2, 3)
    cmp_t = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int))
    c.qsort(values, 5, 4, cmp_t(lambda a, b: a[0] - b[0]))
    assert list(values) == [1, 2, 3, 4, 5], 'qsort callback: %s' % list(values)
    c.ldexp.argtypes, c.ldexp.restype = [ctypes.c_double, ctypes.c_int], ctypes.c_double
    assert c.ldexp(1.5, 3) == 12.0, 'ldexp gave %r' % c.ldexp(1.5, 3)
    return 'strlen, qsort callback, double and int arguments'
run(main)
