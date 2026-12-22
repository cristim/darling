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
import hashlib
def main():
    data = ''.join('%d\n' % i for i in range(1, 20001)).encode('ascii')  # seq 1 20000
    # digests of that data from the host's coreutils
    want = [
        ('md5', 'e071f707df7bbeee2a6a1eb48011ddd0'),
        ('sha1', '49972ff155d0d5fb6bb9d8f18a7a4c4a2ea9562c'),
        ('sha256', 'f6351f5ead9a700e34275480b3856ea738122a7c57bdeb744a631251c069587a'),
        ('sha384', '65ac75a56df439df93ff03f077d555b8f6d11042c7fe2df97f5492e333684df39f48f7b2a63416ce5e5e734d7d67a1e6'),
        ('sha512', '7686a0fb0b50564b3e6f2e2ab9bdcbd55d450d1add4bc3ad888d32c51013c3e86eb9d4d89466904cc65a049c1b8e38615df616b31902701b1c81216a9cc5b42b'),
    ]
    for algorithm, value in want:
        got = hashlib.new(algorithm, data).hexdigest()
        assert got == value, '%s %s, want %s' % (algorithm, got, value)
    return 'md5 sha1 sha256 sha384 sha512'
run(main)
