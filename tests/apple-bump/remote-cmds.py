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
import os, shutil, socket, struct, subprocess, tempfile, threading, time

def telnet_server(listener):
    connection = listener.accept()[0]
    connection.sendall(b'hello from the server\r\n')
    time.sleep(2)
    connection.close()

def tftp_server(server, data):
    request, client = server.recvfrom(1500)
    assert struct.unpack('!H', request[:2])[0] == 1, repr(request)
    blocks = [data[i:i + 512] for i in range(0, len(data) + 1, 512)]
    for number, block in enumerate(blocks, 1):
        for attempt in range(5):
            server.sendto(struct.pack('!HH', 3, number) + block, client)
            answer = server.recvfrom(1500)[0]
            if answer[:4] == struct.pack('!HH', 4, number):
                break

def start(target, *arguments):
    thread = threading.Thread(target=target, args=arguments)
    thread.daemon = True
    thread.start()

def main():
    for tool in ('telnet', 'tftp', 'logger'):
        if not os.access('/usr/bin/' + tool, os.X_OK):
            done('SKIP', 'no %s in the guest' % tool)
    listener = socket.socket()
    listener.bind(('127.0.0.1', 0))
    listener.listen(1)
    start(telnet_server, listener)
    telnet = subprocess.Popen(['/usr/bin/telnet', '127.0.0.1', str(listener.getsockname()[1])], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    output = telnet.stdout.read()
    telnet.wait()
    print(output)
    assert b'hello from the server' in output, 'telnet'

    work = tempfile.mkdtemp()
    data = b'0123456789abcdef' * 100
    server = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    server.bind(('127.0.0.1', 0))
    server.settimeout(10)
    start(tftp_server, server, data)
    tftp = subprocess.Popen(['/usr/bin/tftp'], cwd=work, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    commands = 'connect 127.0.0.1 %d\nbinary\nget remote.bin local.bin\nquit\n' % server.getsockname()[1]
    print(tftp.communicate(commands.encode())[0])
    received = open(os.path.join(work, 'local.bin'), 'rb').read()
    shutil.rmtree(work)
    assert received == data, 'tftp received %d of %d bytes' % (len(received), len(data))

    logger = subprocess.Popen(['/usr/bin/logger', '-s', '-t', 'applebump', 'logged text'], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    output = logger.communicate()[0]
    assert logger.returncode == 0 and b'applebump' in output and b'logged text' in output, 'logger: %r' % output
    return 'telnet, tftp, logger'
run(main)
