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
# libcups writes an IPP request to a file, reads it back, and finds the same attributes.
import ctypes, os, shutil, tempfile
from ctypes import c_char_p, c_int, c_size_t, c_void_p
IPP_PRINT_JOB, IPP_STATE_DATA, TAG_OPERATION, TAG_JOB, TAG_INTEGER, TAG_NAME, TAG_KEYWORD = 2, 3, 1, 2, 0x21, 0x42, 0x44
def main():
    cups = ctypes.CDLL('/usr/lib/libcups.2.dylib')
    def f(name, res, *args):
        fn = getattr(cups, name); fn.restype, fn.argtypes = res, args; return fn
    new_request, new = f('ippNewRequest', c_void_p, c_int), f('ippNew', c_void_p)
    add_string = f('ippAddString', c_void_p, c_void_p, c_int, c_int, c_char_p, c_char_p, c_char_p)
    add_integer = f('ippAddInteger', c_void_p, c_void_p, c_int, c_int, c_char_p, c_int)
    find = f('ippFindAttribute', c_void_p, c_void_p, c_char_p, c_int)
    get_string = f('ippGetString', c_char_p, c_void_p, c_int, c_void_p)
    get_integer = f('ippGetInteger', c_int, c_void_p, c_int)
    delete, length = f('ippDelete', None, c_void_p), f('ippLength', c_size_t, c_void_p)
    write, read = f('ippWriteFile', c_int, c_int, c_void_p), f('ippReadFile', c_int, c_int, c_void_p)
    get_operation = f('ippGetOperation', c_int, c_void_p)
    d = tempfile.mkdtemp()
    try:
        name = b'Darling \xc3\xa9 job'
        r = new_request(IPP_PRINT_JOB)
        assert add_string(r, TAG_OPERATION, TAG_NAME, b'job-name', None, name), 'ippAddString'
        assert add_string(r, TAG_JOB, TAG_KEYWORD, b'media', None, b'iso_a4_210x297mm'), 'ippAddString'
        assert add_integer(r, TAG_JOB, TAG_INTEGER, b'copies', 7), 'ippAddInteger'
        path = os.path.join(d, 'request')
        fd = os.open(path, os.O_RDWR | os.O_CREAT, 0o600)
        assert write(fd, r) == IPP_STATE_DATA, 'ippWriteFile'
        assert os.path.getsize(path) == length(r), 'wrote %d of %d bytes' % (os.path.getsize(path), length(r))
        os.lseek(fd, 0, 0)
        c = new()
        assert read(fd, c) == IPP_STATE_DATA, 'ippReadFile'
        assert get_operation(c) == IPP_PRINT_JOB, 'operation %d' % get_operation(c)
        assert get_string(find(c, b'job-name', TAG_NAME), 0, None) == name, 'job-name'
        assert get_string(find(c, b'media', TAG_KEYWORD), 0, None) == b'iso_a4_210x297mm', 'media'
        assert get_integer(find(c, b'copies', TAG_INTEGER), 0) == 7, 'copies'
        assert not find(c, b'sides', TAG_KEYWORD), 'found an attribute that was not sent'
        os.lseek(fd, 0, 0); os.ftruncate(fd, 40)
        broken = new()
        assert read(fd, broken) != IPP_STATE_DATA, 'accepted a truncated request'
        delete(r); delete(c); delete(broken); os.close(fd)
        return '3 attributes'
    finally:
        shutil.rmtree(d)
run(main)
