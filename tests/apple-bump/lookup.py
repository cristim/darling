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
import pwd, socket
def main():
    addresses = [a[4][0] for a in socket.getaddrinfo('localhost', 80, 0, socket.SOCK_STREAM)]
    assert '127.0.0.1' in addresses, repr(addresses)
    root = pwd.getpwnam('root')
    assert root.pw_uid == 0 and root.pw_dir.startswith('/'), repr(root)
    return 'localhost %s, root %s' % (' '.join(addresses), root.pw_dir)
run(main)
