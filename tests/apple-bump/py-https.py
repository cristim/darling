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
import ssl, threading, urllib2, BaseHTTPServer
import os, subprocess, tempfile
CNF = """[req]
distinguished_name = dn
prompt = no
x509_extensions = ext
[dn]
CN = 127.0.0.1
[ext]
subjectAltName = IP:127.0.0.1,DNS:localhost
basicConstraints = critical,CA:TRUE
"""
def certificate():
    # a throwaway loopback certificate, only test data, made anew by the guest's openssl on every run
    d = tempfile.mkdtemp(prefix='applebump.')
    cnf, cert, key = [os.path.join(d, n) for n in ('req.cnf', 'cert.pem', 'key.pem')]
    open(cnf, 'w').write(CNF)
    subprocess.check_call(['/usr/bin/openssl', 'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-sha256',
                           '-days', '30', '-config', cnf, '-keyout', key, '-out', cert])
    return cert, key
class Handler(BaseHTTPServer.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-Length', '9')
        self.end_headers()
        self.wfile.write(b'loopback\n')
def main():
    cert, key = certificate()
    server = BaseHTTPServer.HTTPServer(('127.0.0.1', 0), Handler)
    server.socket = ssl.wrap_socket(server.socket, keyfile=key, certfile=cert, server_side=True)
    t = threading.Thread(target=server.serve_forever)
    t.daemon = True
    t.start()
    # Python 2.7 does not match IP addresses against certificates
    url = 'https://localhost:%d/' % server.server_port
    def fetch(context):
        opener = urllib2.build_opener(urllib2.ProxyHandler({}), urllib2.HTTPSHandler(context=context))
        return opener.open(url, timeout=20).read()
    body = fetch(ssl.create_default_context(cafile=cert))
    assert body == b'loopback\n', repr(body)
    try:
        fetch(ssl.create_default_context())
    except (urllib2.URLError, ssl.SSLError):
        server.shutdown()
        return '%s; untrusted certificate refused' % ssl.OPENSSL_VERSION
    raise AssertionError('self-signed certificate accepted without its CA')
run(main)
