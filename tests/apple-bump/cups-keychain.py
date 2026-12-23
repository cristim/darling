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
# libcups saves a certificate to a keychain file and loads the same one back.
import ctypes, hashlib, os, shutil, ssl, tempfile
from ctypes import c_char_p, c_int, c_size_t, c_ubyte, c_uint32, c_void_p
NAME = b'printer.example.com'
# self-signed, CN and DNS name printer.example.com, valid until 2046; its key was thrown away
PEM = '''
-----BEGIN CERTIFICATE-----
MIIDMTCCAhmgAwIBAgIUGMU17TEpO+elkXWQymhsAiygxFYwDQYJKoZIhvcNAQEL
BQAwHjEcMBoGA1UEAwwTcHJpbnRlci5leGFtcGxlLmNvbTAeFw0yNjEyMjMwMjQ2
MTBaFw00NjEyMTgwMjQ2MTBaMB4xHDAaBgNVBAMME3ByaW50ZXIuZXhhbXBsZS5j
b20wggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQC55tT6upWw/6QlQOSl
ycwdINbwEudZMnjIeU7QDzFCz5khVcbQlPYZcyHDRcmytKZf6/yot2sedK1sqjbY
+U412j+UeG9QHaEHAH0Tl/fOx/TB1t53+v+naxWt0rh48d/qVtAEcx3h0iXqYoAa
RgUWI2Q1i4Ad3B+SI5COKb0Nl3zx+SYmd7l8FOhGjxtCBvG47hluchj94Bk1elTp
7339Si5j3cJdMRCi0spvAYCB6xAZlAhLK/7CRapZExDdA+iPan4hU33ATF2/jIR/
+vpc4MJ9x1hJBiUpPAx2Qn4hyEqJdaXolvJLuRgho2xxAaFDm8pgDce8Qnh3W7Ud
Y2+9AgMBAAGjZzBlMB0GA1UdDgQWBBTxjjMIeCncdQ1rQ0zP5rmszjlTjzAPBgNV
HRMBAf8EBTADAQH/MB4GA1UdEQQXMBWCE3ByaW50ZXIuZXhhbXBsZS5jb20wEwYD
VR0lBAwwCgYIKwYBBQUHAwEwDQYJKoZIhvcNAQELBQADggEBAKxwfzV0fDMxrnhp
y0kqt8DaHrNblr+B8S9TYDvsg3F5B7GuX6faldASQLdKw5AcFB/sx18Qul3La9Od
nc3mgaVep1d5VtDOs6j6/8fzDLAN6BhaDXd+BWpJFG3eGd+e9pSU/E6oLtDoyXLK
9yAsdAY+zcCDRzYFf1CwUhLgCkMAt79WaHFZZZklUJ1Jn1EOf4oUuFOZnO9hBG1q
Lv+n4a1D/QykzDsaCuJIspvrknvV93/im8fVZhmrvA/zhJPl4kbVewa1ztwlIWaA
zlMJxBfMHMe4qGvOytcDOXkf5a8C/FL9G9GSZAqhGpIoxGRW+uwQSqIVfY4cZrAM
djPbMIs=
-----END CERTIFICATE-----
'''
def main():
    cups = ctypes.CDLL('/usr/lib/libcups.2.dylib')
    security = ctypes.CDLL('/System/Library/Frameworks/Security.framework/Security')
    def f(lib, name, res, *args):
        fn = getattr(lib, name); fn.restype, fn.argtypes = res, args; return fn
    new, add = f(cups, 'cupsArrayNew', c_void_p, c_void_p, c_void_p), f(cups, 'httpAddCredential', c_int, c_void_p, c_char_p, c_size_t)
    load = f(cups, 'httpLoadCredentials', c_int, c_char_p, ctypes.POINTER(c_void_p), c_char_p)
    save = f(cups, 'httpSaveCredentials', c_int, c_char_p, c_void_p, c_char_p)
    text = f(cups, 'httpCredentialsString', c_size_t, c_void_p, c_char_p, c_size_t)
    create = f(security, 'SecKeychainCreate', c_int, c_char_p, c_uint32, c_char_p, c_ubyte, c_void_p, ctypes.POINTER(c_void_p))
    der = ssl.PEM_cert_to_DER_cert(PEM.strip())
    d = tempfile.mkdtemp()
    try:
        path = os.path.join(d, 'test.keychain')
        keychain, loaded = c_void_p(), c_void_p()
        status = create(path, 4, b'test', 0, None, ctypes.byref(keychain))
        assert status == 0, 'SecKeychainCreate: %d' % status
        assert load(path, ctypes.byref(loaded), NAME) != 0, 'loaded a certificate from an empty keychain'
        credentials = new(None, None)
        assert add(credentials, der, len(der)) == 0, 'httpAddCredential'
        assert save(path, credentials, b'other.example.com') != 0, 'saved under a name the certificate does not have'
        assert save(path, credentials, NAME) == 0, 'httpSaveCredentials'
        assert load(path, ctypes.byref(loaded), NAME) == 0 and loaded, 'httpLoadCredentials'
        s = ctypes.create_string_buffer(1024)
        text(loaded, s, len(s))
        assert s.value.startswith(NAME) and s.value.endswith(hashlib.md5(der).hexdigest().upper()), repr(s.value)
        return s.value
    finally:
        shutil.rmtree(d)
run(main)
