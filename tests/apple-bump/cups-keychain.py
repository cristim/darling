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
# libcups makes a server certificate in a keychain file, and saves it to and loads it from a second one.
import ctypes, os, shutil, tempfile, time
from ctypes import c_char_p, c_int, c_long, c_size_t, c_void_p
def main():
    cups = ctypes.CDLL('/usr/lib/libcups.2.dylib')
    def f(name, res, *args):
        fn = getattr(cups, name); fn.restype, fn.argtypes = res, args; return fn
    make = f('cupsMakeServerCredentials', c_int, c_char_p, c_char_p, c_int, c_void_p, c_long)
    load = f('httpLoadCredentials', c_int, c_char_p, ctypes.POINTER(c_void_p), c_char_p)
    save = f('httpSaveCredentials', c_int, c_char_p, c_void_p, c_char_p)
    text = f('httpCredentialsString', c_size_t, c_void_p, c_char_p, c_size_t)
    valid = f('httpCredentialsAreValidForName', c_int, c_void_p, c_char_p)
    error = f('cupsLastErrorString', c_char_p)
    name = b'printer.example.com'
    def loaded(path):
        credentials = c_void_p()
        assert load(path, ctypes.byref(credentials), name) == 0 and credentials, 'load from %s' % os.path.basename(path)
        s = ctypes.create_string_buffer(1024)
        text(credentials, s, len(s))
        assert name in s.value, 'credentials say %r' % s.value
        return credentials, s.value
    d = tempfile.mkdtemp()
    try:
        a, b = os.path.join(d, 'a.keychain'), os.path.join(d, 'b.keychain')
        assert make(a, name, 0, None, int(time.time()) + 86400), 'make: %s' % error()
        credentials, first = loaded(a)
        assert valid(credentials, name) and not valid(credentials, b'other.example.com'), 'name check'
        for _ in range(2):  # the second save replaces the first
            assert save(b, credentials, name) == 0, 'save: %s' % error()
        assert loaded(b)[1] == first, 'a different certificate came back'
        return first
    finally:
        shutil.rmtree(d)
run(main)
