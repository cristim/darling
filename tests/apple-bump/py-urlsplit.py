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
import urlparse
def main():
    r = urlparse.urlsplit(u'http://b\xfccher.example:8080/\xfc?q=\xe9#f')
    assert (r.scheme, r.netloc, r.path, r.query, r.fragment) == (
        u'http', u'b\xfccher.example:8080', u'/\xfc', u'q=\xe9', u'f'), repr(r)
    assert r.port == 8080 and r.hostname == u'b\xfccher.example', repr((r.hostname, r.port))
    # a netloc character that NFKC turns into a delimiter must be refused (2.7.17 and later)
    try:
        bad = urlparse.urlsplit(u'http://evil.example\uff03@good.example/')
    except ValueError:
        return 'unicode netloc, NFKC delimiter refused'
    raise AssertionError('fullwidth number sign accepted: %r' % (bad,))
run(main)
