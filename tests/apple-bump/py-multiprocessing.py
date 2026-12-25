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
import os, multiprocessing
from multiprocessing import reduction
def child(conn):
    fd = reduction.recv_handle(conn)
    os.write(fd, b'from child %d' % os.getpid())
    os.close(fd)
    conn.send(os.getpid())
def main():
    here, there = multiprocessing.Pipe()
    p = multiprocessing.Process(target=child, args=(there,))
    p.daemon = True
    p.start()
    r, w = os.pipe()
    reduction.send_handle(here, w, p.pid)
    os.close(w)
    assert here.poll(30), 'child did not answer'
    pid = here.recv()
    got = os.read(r, 100)
    p.join(10)
    assert got == b'from child %d' % pid and pid != os.getpid(), 'read %r' % got
    assert p.exitcode == 0, 'child exit %s' % p.exitcode
    return 'fd passed to pid %d' % pid
run(main)
