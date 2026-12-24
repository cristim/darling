# Issue reports about programs, each downloaded from its project's own site and checked against a fixed
# SHA-256 where the site does not replace the file. usage: apps.py <issue>. Runs with the guest's python2.7.
import hashlib
import os
import resource
import signal
import base64
import socket
import struct
import subprocess
import sys
import tempfile
import time
import zipfile
import zlib

ARM = os.uname()[4] == 'arm64'
# seconds for one whole run, a little below the limits in the test list
BUDGET = {'759': 225, '930': 165, '956': 405, '1454': 245, '1491': 115, '1689': 240, '1690': 95, '1691': 425, '1769': 640,
          '357': 700, '783': 300, '1350': 300, '1596': 300, '1687': 300, '1492': 300}
running = []


def say(text):
    sys.stdout.write(text + '\n')
    sys.stdout.flush()


def result(issue, verdict, detail):
    say('RESULT %s: %s: %s' % (issue, verdict, detail))
    return 1 if verdict == 'reproduced' else 0


# seconds without new output at the end of the last command, and since its watched line appeared
last = {'quiet': 0, 'watched': None}


def bounded(name):
    """The start and the end of a file, however large it is."""
    with open(name, 'rb') as stream:
        head = stream.read(1 << 19)
        stream.seek(0, 2)
        size = stream.tell()
        if size <= len(head):
            return head
        stream.seek(max(len(head), size - (1 << 19)))
        return head + stream.read(1 << 19)


NOT_STARTED = 'not started'


def run(command, limit, cwd=None, env=None, text=None, fsize=None, watch=None, until=None):
    """Returns (exit status, None after the time limit or when until() is true, NOT_STARTED; output)."""
    output = tempfile.NamedTemporaryFile()
    source = tempfile.TemporaryFile()
    if text:
        source.write(text)
        source.seek(0)
    say('$ ' + ' '.join(command))

    def prepare():
        os.setsid()
        for number in (signal.SIGPIPE, signal.SIGXFSZ):
            signal.signal(number, signal.SIG_DFL)
        if fsize:
            resource.setrlimit(resource.RLIMIT_FSIZE, (fsize, fsize))

    try:
        process = subprocess.Popen(command, stdin=source, stdout=output, stderr=subprocess.STDOUT,
                                   cwd=cwd, env=env, preexec_fn=prepare)
    except OSError as error:
        say(str(error))
        return NOT_STARTED, str(error)
    running[:] = [process.pid]
    end = time.time() + limit
    size, changed, seen = 0, time.time(), None
    while process.poll() is None and time.time() < end:
        time.sleep(0.5)
        try:
            if until and until():
                break
        except Exception:
            os.killpg(process.pid, signal.SIGKILL)
            raise
        now = os.path.getsize(output.name)
        if now != size:
            size, changed = now, time.time()
            if watch and seen is None and watch in bounded(output.name):
                seen = changed
    last['quiet'] = time.time() - changed
    last['watched'] = None if seen is None else time.time() - seen
    status = process.poll()
    if status is None:
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except OSError:
            pass
        for _ in range(20):
            if process.poll() is not None:
                break
            time.sleep(0.5)
    data = bounded(output.name)
    say(data[-3000:])
    say('status %s%s' % (status, ' (time limit %d s)' % limit if status is None else ''))
    return status, data


def download(url, digest, name, limit):
    status, _ = run(['/usr/bin/curl', '-fsSL', '--retry', '2', '-m', str(limit), '-o', name, url], limit + 10)
    if status != 0:
        return 'download failed (curl status %s)' % status
    hasher = hashlib.sha256()
    with open(name, 'rb') as stream:
        while True:
            block = stream.read(1 << 20)
            if not block:
                break
            hasher.update(block)
    if hasher.hexdigest() != digest:
        return 'downloaded file has another SHA-256: ' + hasher.hexdigest()
    return None


def install(package, limit, verbose=False, watch=None):
    command = ['/usr/bin/sudo']
    if verbose:
        command.append('STUB_VERBOSE=1')
    return run(command + ['installer', '-pkg', package, '-target', '/'], limit, watch=watch)


def scripts_tmp_failure(output):
    if 'Cannot create temporary directory for scripts' in output:
        result('1656', 'reproduced', 'installer: Cannot create temporary directory for scripts')
        result('1458', 'reproduced', 'installer: Cannot create temporary directory for scripts')
        return 1
    return 0


def out_of_time(issue):
    for pid in running:
        try:
            os.killpg(pid, signal.SIGKILL)
        except OSError:
            pass
    result(issue, 'cannot tell', 'the test ran out of its own time (%d s), see the last command' % BUDGET[issue])
    os._exit(0)


# Reported: hdiutil attach of the Audacity image ends with "Abort trap: 6".
def issue_759():
    name, digest = (('arm64', 'fd462da6204cbf9758b44c7ce1c29d5fe5cab4f31ba308d33c125f1b170401c3') if ARM else
                    ('x86_64', '4bf24e9f68e4af31dc47a6b1d02a44a74b537bdb88298d3bc14be55fb1fe6e58'))
    error = download('https://github.com/audacity/audacity/releases/download/Audacity-4.0.2/'
                     'audacity-macOS-4.0.2-%s.dmg' % name, digest, 'audacity.dmg', 60)
    if error:
        return result('759', 'cannot tell', error)
    status, output = run(['hdiutil', 'attach', os.path.abspath('audacity.dmg')], 90)
    if status in (-6, -11, 134, 139) or 'Abort trap' in output:
        return result('759', 'reproduced', 'hdiutil attach crashed (status %s)' % status)
    if status is None:
        return result('759', 'cannot tell', 'hdiutil attach did not finish in 90 s, which is not the reported abort')
    mounts = [line[line.index('/Volumes/'):].strip() for line in output.splitlines() if '/Volumes/' in line]
    if status != 0 or not mounts:
        return result('759', 'cannot tell', 'attach failed without a crash (status %s); see output (no FUSE?)' % status)
    status, listing = run(['ls', mounts[-1]], 30)
    run(['hdiutil', 'detach', mounts[-1]], 30)
    if status == 0 and '.app' in listing:
        return result('759', 'not reproduced', 'the current Audacity image mounts and shows the application')
    return result('759', 'cannot tell', 'mounted, but no application is listed')


# Reported: SBCL 2.2.9 x86-64 prints its preamble and exits without evaluating anything.
def issue_930():
    if ARM:
        return result('930', 'cannot tell', 'the report is about the x86-64 binary')
    error = download('http://downloads.sourceforge.net/project/sbcl/sbcl/2.2.9/sbcl-2.2.9-x86-64-darwin-binary.tar.bz2',
                     '6f504b9282c83842c0601600f5e0663209b53b133125ec3334ff7a0bd0037ca6', 'sbcl.tar.bz2', 40)
    if error:
        return result('930', 'cannot tell', error)
    if run(['tar', 'xjf', 'sbcl.tar.bz2'], 30)[0] != 0:
        return result('930', 'cannot tell', 'tar failed')
    root = os.path.abspath('sbcl-2.2.9-x86-64-darwin')
    sbcl = [root + '/src/runtime/sbcl', '--core', root + '/output/sbcl.core', '--no-sysinit', '--no-userinit']
    cap = 4 << 20
    status, output = run(sbcl + ['--non-interactive', '--eval', '(format t "answer=~a~%" (+ 40 2))'], 30, fsize=cap)
    repl_status, repl = run(sbcl, 30, text='(format t "repl=~a~%" (* 6 7))\n(quit)\n', fsize=cap)
    both = output + repl
    if 'CORRUPTION WARNING' in both or 'fatal error encountered in SBCL' in both:
        return result('930', 'reproduced', 'SBCL reports memory corruption')
    silent = [name for name, code, text, answer in (('command line', status, output, 'answer=42'),
                                                    ('REPL', repl_status, repl, 'repl=42'))
              if code is not None and 'This is SBCL' in text and answer not in text]
    if silent:
        return result('930', 'reproduced', 'prints its preamble and exits without evaluating: ' + ', '.join(silent))
    if status == 0 and repl_status == 0 and 'answer=42' in output and 'repl=42' in repl:
        return result('930', 'not reproduced', 'command line evaluation and the REPL work')
    return result('930', 'cannot tell', 'evaluate status %s, REPL status %s, without a reported symptom' % (status, repl_status))


# Reported: yarn and npm say there is no internet connection and keep retrying; a maintainer saw
# "Unimplemented syscall (337)" and ENOSYS from copyfile.
def issue_956():
    name, digest = (('arm64', 'bae4965d29d29bd32f96364eefbe3bca576a03e917ddbb70b9330d75f2cacd76') if ARM else
                    ('x64', 'ed2554677188f4afc0d050ecd8bd56effb2572d6518f8da6d40321ede6698509'))
    node_name = 'node-v18.20.8-darwin-' + name
    error = (download('https://nodejs.org/dist/v18.20.8/%s.tar.gz' % node_name, digest, 'node.tar.gz', 60) or
             download('https://github.com/yarnpkg/yarn/releases/download/v1.22.22/yarn-v1.22.22.tar.gz',
                      '88268464199d1611fcf73ce9c0a6c4d44c7d5363682720d8506f6508addf36a0', 'yarn.tar.gz', 30))
    if error:
        return result('956', 'cannot tell', error)
    for archive in ('node.tar.gz', 'yarn.tar.gz'):
        if run(['tar', 'xzf', archive], 40)[0] != 0:
            return result('956', 'cannot tell', 'tar failed on ' + archive)
    here = os.getcwd()
    node = '%s/%s/bin/node' % (here, node_name)
    env = dict(os.environ, PATH='%s/%s/bin:%s' % (here, node_name, os.environ['PATH']),
               YARN_CACHE_FOLDER=here + '/yarn-cache', npm_config_cache=here + '/npm-cache')
    status, _ = run([node, '--version'], 30, env=env)
    if status != 0:
        return result('956', 'cannot tell', 'node itself does not run (status %s)' % status)
    manifest = '{"name":"t","version":"1.0.0","license":"MIT","dependencies":{"accepts":"1.3.3","express":"4.18.2"}}'
    bad = []
    other = []
    for tool, command in (('yarn', [node, here + '/yarn-v1.22.22/bin/yarn.js', 'install', '--non-interactive']),
                          ('npm', [node, '%s/%s/lib/node_modules/npm/bin/npm-cli.js' % (here, node_name),
                                   'install', '--no-audit', '--no-fund'])):
        os.mkdir('project-' + tool)
        with open('project-%s/package.json' % tool, 'w') as stream:
            stream.write(manifest)
        status, output = run(command, 90, cwd='project-' + tool, env=env)
        markers = ("You don't appear to have an internet connection", 'trouble with your network',
                   'Unimplemented syscall', 'ENOSYS', 'ENOTFOUND', 'ETIMEDOUT')
        found = [marker for marker in markers if marker in output]
        if found:
            outcome = 'warning only, install finished' if status == 0 else 'status %s' % status
            bad.append('%s %s: %s' % (tool, outcome, '; '.join(found)))
        elif status != 0:
            other.append('%s status %s' % (tool, status))
    if bad:
        return result('956', 'reproduced', ', '.join(bad))
    if other:
        return result('956', 'cannot tell', 'no reported message (None = time limit): ' + ', '.join(other))
    return result('956', 'not reproduced', 'yarn install and npm install finish')


# Reported: unzip leaves MacDown.app/Contents/MacOS/MacDown out ("checkdir error" under /private/tmp).
def issue_1491():
    error = download('https://github.com/MacDownApp/macdown/releases/download/v0.7.3/MacDown.app.zip',
                     '57a0568354ee7af694e825f19f9f03b9844c6301c70ea04fb324b6efdf7fdcd0', 'MacDown.app.zip', 40)
    if error:
        return result('1491', 'cannot tell', error)
    names = [n for n in zipfile.ZipFile('MacDown.app.zip').namelist() if not n.endswith('/')]
    bad = []
    unclear = []
    for target in (os.path.abspath('out'), tempfile.mkdtemp(prefix='issue1491-', dir='/private/tmp')):
        status, _ = run(['/usr/bin/unzip', '-qq', '-o', os.path.abspath('MacDown.app.zip'), '-d', target], 30)
        missing = [n for n in names if not os.path.lexists(os.path.join(target, n))]
        binary = os.path.isfile(target + '/MacDown.app/Contents/MacOS/MacDown')
        say('\n'.join(missing[:10]))
        summary = '%s: status %s, %d of %d entries missing' % (target, status, len(missing), len(names))
        if status is not None and (missing or not binary):
            bad.append(summary)
        elif status not in (0, 1):
            unclear.append(summary)
    if bad:
        return result('1491', 'reproduced', '; '.join(bad))
    if unclear:
        return result('1491', 'cannot tell', '; '.join(unclear))
    return result('1491', 'not reproduced', 'all %d entries are extracted, in the work directory and in /private/tmp' % len(names))


# Reported: sudo installer of PowerShell 7.5.4 fails in postinstall: "/etc/shells: Permission denied".
def issue_1689():
    name, digest = (('arm64', '027fbaf50c744a63d2fe13a3edafbdb60a08af646e8d553833f0ebc1eb3fbe42') if ARM else
                    ('x64', '8a8d1e8aed81f97ee9d8b2c756bd512e29d8d1a9660ba2aee7ac2e3171b06106'))
    error = download('https://github.com/PowerShell/PowerShell/releases/download/v7.5.4/powershell-7.5.4-osx-%s.pkg' % name,
                     digest, 'powershell.pkg', 60)
    if error:
        return result('1689', 'cannot tell', error)
    status, output = install(os.path.abspath('powershell.pkg'), 160, True)
    scripts = scripts_tmp_failure(output)
    if '/etc/shells: Permission denied' in output:
        return result('1689', 'reproduced', 'postinstall: /etc/shells: Permission denied')
    shells = open('/etc/shells').read() if os.path.exists('/etc/shells') else ''
    if status == 0 and 'pwsh' in shells:
        return result('1689', 'not reproduced', 'the package installs and postinstall added pwsh to /etc/shells') or scripts
    return result('1689', 'cannot tell', 'installer status %s without the reported message' % status) or scripts


# Reported: installing the Go 1.20.14 package stops at "Fixing permissions".
def issue_1691():
    name, digest = (('arm64', '94405959b9fb02cfecc97221d42ffe2e144b72b29fbc416b18cebd0295005507') if ARM else
                    ('amd64', '9e8c08e75fe74770e56fbee94fb3be28f17c8447b477864aa4561e0def4697a7'))
    error = download('https://dl.google.com/go/go1.20.14.darwin-%s.pkg' % name, digest, 'go.pkg', 90)
    if error:
        return result('1691', 'cannot tell', error)
    status, output = install(os.path.abspath('go.pkg'), 310, True, watch='Fixing permissions')
    scripts = scripts_tmp_failure(output)
    fixing = last['watched']
    if status is None and fixing is not None and fixing >= 180:
        return result('1691', 'reproduced', 'still at "Fixing permissions" %d s after that line' % fixing)
    if status == 0 and os.path.exists('/usr/local/go/bin/go'):
        return result('1691', 'not reproduced', 'the package installs') or scripts
    return result('1691', 'cannot tell', 'installer status %s, seconds since "Fixing permissions": %s'
                  % (status, fixing)) or scripts


# Reported: go 1.21.4 cannot download modules: "net/http: TLS handshake timeout".
def issue_1454():
    name, digest = (('arm64', '8b7caf2ac60bdff457dba7d4ff2a01def889592b834453431ae3caecf884f6a5') if ARM else
                    ('amd64', 'cd3bdcc802b759b70e8418bc7afbc4a65ca73a3fe576060af9fc8a2a5e71c3b8'))
    error = download('https://dl.google.com/go/go1.21.4.darwin-%s.tar.gz' % name, digest, 'go.tar.gz', 60)
    if error:
        return result('1454', 'cannot tell', error)
    if run(['tar', 'xzf', 'go.tar.gz'], 90)[0] != 0:
        return result('1454', 'cannot tell', 'tar failed')
    here = os.getcwd()
    os.mkdir('module')
    with open('module/go.mod', 'w') as stream:
        stream.write('module example.com/t\n\ngo 1.21\n\nrequire (\n\tgithub.com/sirupsen/logrus v1.9.3\n'
                     '\tgolang.org/x/sys v0.9.0\n)\n')
    env = dict(os.environ, GOROOT=here + '/go', GOPATH=here + '/gopath', GOCACHE=here + '/gocache',
               GOTOOLCHAIN='local')
    status, output = run([here + '/go/bin/go', 'mod', 'download', '-x'], 80, cwd='module', env=env)
    if 'TLS handshake timeout' in output:
        return result('1454', 'reproduced', 'net/http: TLS handshake timeout')
    if status == 0:
        return result('1454', 'not reproduced', 'go mod download fetches both modules')
    return result('1454', 'cannot tell', 'go mod download status %s without the reported message' % status)


# Reported: Boxer 1.4.0 dies in dyld: "Library not loaded: @rpath/Ogg.framework", stat() errno=63.
def issue_1690():
    if ARM:
        return result('1690', 'cannot tell', 'the report is about the x86 application')
    error = download('https://github.com/alinebee/Boxer/releases/download/v1.4.0/boxer-1.4.0.zip',
                     'a75f9149612f90fa78f1016a6edef34ed600334f7170d624b083a310ae4c904e', 'boxer.zip', 30)
    if error:
        return result('1690', 'cannot tell', error)
    if run(['/usr/bin/unzip', '-qq', '-o', 'boxer.zip'], 30)[0] not in (0, 1):
        return result('1690', 'cannot tell', 'unzip failed')
    found = [root for root, _, files in os.walk('.') if root.endswith('Boxer.app/Contents/MacOS') and 'Boxer' in files]
    if not found:
        return result('1690', 'cannot tell', 'no Boxer executable in the archive')
    status, output = run(['./Boxer'], 20, cwd=found[0], fsize=4 << 20,
                         env=dict(os.environ, STUB_VERBOSE='1', DYLD_PRINT_LIBRARIES='1'))
    if 'errno=63' in output:
        return result('1690', 'reproduced', 'dyld: stat() failed with errno=63')
    if 'Library not loaded' in output or 'Symbol not found' in output:
        return result('1690', 'cannot tell', 'dyld stops at another library or symbol, see output')
    if any('loaded:' in line and 'Ogg.framework' in line for line in output.splitlines()):
        return result('1690', 'not reproduced', 'dyld loads the bundled Ogg.framework (status %s without a display)' % status)
    return result('1690', 'cannot tell', 'no line shows that Ogg.framework was loaded (status %s)' % status)


# Reported: installing Python 3.10.6 fails with "pthread_cond_signal: Resource temporarily
# unavailable" (#1769); "python3 -m pip install requests --debug" freezes (#1602).
def issue_1769():
    error = download('https://www.python.org/ftp/python/3.10.6/python-3.10.6-macos11.pkg',
                     '6c62760332dcadffae3c2d84e602a19eddd37ae405c4151caa5aa3a94f61c0e5', 'python.pkg', 60)
    if error:
        result('1602', 'cannot tell', error)
        return result('1769', 'cannot tell', error)
    status, output = install(os.path.abspath('python.pkg'), 280)
    scripts = scripts_tmp_failure(output)
    markers = ('Resource temporarily unavailable', 'PyCOND_SIGNAL')
    library = '/Library/Frameworks/Python.framework/Versions/3.10/lib/python3.10'
    python = '/Library/Frameworks/Python.framework/Versions/3.10/bin/python3'
    compiled = None
    if os.path.exists(python) and not any(marker in output for marker in markers):
        # the step that failed in the report, once more, without the files that are broken on purpose
        compiled, again = run(['/usr/bin/sudo', python, '-E', '-s', library + '/compileall.py', '-f', '-q', '-j', '0',
                               '-x', 'bad_coding|badsyntax|site-packages|lib2to3/tests/data|test_lib2to3/data', library], 90)
        output += again
    if any(marker in output for marker in markers):
        first = result('1769', 'reproduced', 'pthread_cond_signal fails while the package compiles its library')
    elif status == 0 and compiled == 0:
        first = result('1769', 'not reproduced', 'the package installs and compileall -j0 runs')
    else:
        first = result('1769', 'cannot tell', 'installer status %s, compileall status %s, without the reported message'
                       % (status, compiled))
    if not os.path.exists(python):
        result('1602', 'cannot tell', 'no python3 to run pip with')
        return first or scripts
    status, output = run([python, '-m', 'pip', 'install', 'requests', '--debug'], 150)
    if status is None and last['quiet'] >= 90:
        second = result('1602', 'reproduced', 'pip install requests froze: no output for %d s' % last['quiet'])
    elif status == 0:
        second = result('1602', 'not reproduced', 'pip install requests finishes (brew fetch is not covered)')
    else:
        second = result('1602', 'cannot tell', 'pip did not succeed and did not freeze (status %s)' % status)
    return first or second or scripts


def fetch(url, digest, name, limit):
    """As download(), but a file that its site replaces now and then has no fixed SHA-256: it is printed."""
    error = download(url, digest or '', name, limit)
    if digest is None and error and 'another SHA-256' in error:
        say(name + ' is ' + error.split()[-1])
        return None
    return error


def crashed(status):
    """Ended by SIGILL, SIGTRAP, SIGABRT, SIGFPE, SIGBUS, SIGSEGV or SIGSYS (Darwin's numbers)."""
    return status in [sign * number + base for number in (4, 5, 6, 8, 10, 11, 12) for sign, base in ((-1, 0), (1, 128))]


def missing(output):
    return [line.strip()[:300] for line in output.splitlines()
            if 'Library not loaded' in line or 'Symbol not found' in line or 'symbol not found' in line]


# Reported: Homebrew does not install or fetch anything (#357, #1430, #1532, #1602, #1655).
def issue_357():
    error = fetch('https://github.com/Homebrew/brew/archive/refs/tags/7.0.22.tar.gz',
                  '61e380c62ee55be46d253cec47ea0e1df2d8c5bda0eabde7feb24aaae6404689', 'brew.tar.gz', 60)
    if error:
        return result('357', 'cannot tell', error)
    if run(['tar', 'xzf', 'brew.tar.gz'], 60)[0] != 0:
        return result('357', 'cannot tell', 'tar failed')
    brew = os.path.abspath('brew-7.0.22/bin/brew')
    env = dict(os.environ, HOMEBREW_NO_AUTO_UPDATE='1', HOMEBREW_NO_ANALYTICS='1', HOMEBREW_NO_ENV_HINTS='1',
               HOMEBREW_NO_INSTALL_CLEANUP='1', HOMEBREW_CACHE=os.path.abspath('cache'))
    run(['/usr/bin/sw_vers'], 10)
    run(['/usr/bin/git', '--version'], 20)
    done = []
    for name, command, limit in (('version', [brew, '--version'], 40), ('config', [brew, 'config'], 200),
                                 ('fetch', [brew, 'fetch', '--verbose', 'hello'], 160),
                                 ('install', [brew, 'install', '--verbose', 'hello'], 160)):
        status, output = run(command, limit, env=env)
        broken = [line.strip()[:200] for line in output.splitlines()
                  if 'Segmentation fault' in line or 'Abort trap' in line or 'Bus error' in line or 'Illegal instruction' in line
                  or line.startswith('dyld')]
        if broken or crashed(status):
            return result('357', 'reproduced', 'brew %s: %s' % (name, broken[0] if broken else 'status %s' % status))
        if status is None and last['quiet'] >= 90:
            return result('357', 'reproduced', 'brew %s gives nothing new for %d s and does not end' % (name, last['quiet']))
        if status != 0:
            return result('357', 'cannot tell', 'brew %s: status %s; before it worked: %s; see its message' % (name, status, done))
        done.append(name)
    status, output = run([os.path.dirname(brew) + '/hello'], 20)
    if status == 0 and 'Hello' in output:
        return result('357', 'not reproduced', 'brew fetches and installs a formula, and it runs (the install script was not run)')
    return result('357', 'cannot tell', 'brew installed hello, but it does not run (status %s)' % status)


class Screen(object):
    """The X server of the test, asked directly, so that the answer does not come from Darling's own window list."""

    def __init__(self):
        number = os.environ['DISPLAY'].split(':')[1].split('.')[0]
        self.socket = socket.socket(socket.AF_UNIX)
        self.socket.settimeout(20)
        for place in ('/Volumes/SystemRoot', ''):
            try:
                self.socket.connect(place + '/tmp/.X11-unix/X' + number)
                break
            except socket.error as error:
                failure = error
        else:
            raise failure
        self.socket.sendall(struct.pack('<BxHHHHxx', 0x6c, 11, 0, 0, 0))
        head = self.read(8)
        body = self.read(struct.unpack('<H', head[6:8])[0] * 4)
        if head[0:1] != b'\1':
            raise IOError('the X server refuses the connection')
        vendor, _, _, formats = struct.unpack('<HHBB', body[16:22])
        place = 32 + (vendor + 3) // 4 * 4 + 8 * formats
        self.root = struct.unpack('<I', body[place:place + 4])[0]
        self.size = struct.unpack('<HH', body[place + 20:place + 24])
        self.old = set(self.windows())

    def read(self, count):
        data = b''
        while len(data) < count:
            block = self.socket.recv(count - len(data))
            if not block:
                raise IOError('the X server closed the connection')
            data += block
        return data

    def ask(self, request):
        """The reply, or None for an error (a window can go away at any time)."""
        self.socket.sendall(request)
        while True:
            head = self.read(32)
            kind = ord(head[0:1])
            if kind == 0:
                return None
            if kind == 1:
                return head + self.read(struct.unpack('<I', head[4:8])[0] * 4)

    def windows(self):
        """The visible top-level windows of some size: id -> (x, y, width, height)."""
        found = {}
        tree = self.ask(struct.pack('<BxHI', 15, 2, self.root))
        for window in struct.unpack('<%dI' % struct.unpack('<H', tree[16:18])[0], tree[32:]):
            attributes = self.ask(struct.pack('<BxHI', 3, 2, window))
            geometry = self.ask(struct.pack('<BxHI', 14, 2, window))
            if attributes and geometry and ord(attributes[26:27]) == 2:
                x, y, width, height = struct.unpack('<hhHH', geometry[12:20])
                if width >= 100 and height >= 60:
                    found[window] = (x, y, width, height)
        return found

    def new(self):
        return dict((window, place) for window, place in self.windows().items() if window not in self.old)

    def picture(self):
        """Prints the screen at half size as a PNG; returns for each new window its size and number of colours."""
        width, height = self.size
        image = self.ask(struct.pack('<BBHIhhHHI', 73, 2, 5, self.root, 0, 0, width, height, 0xffffffff))
        if image is None or len(image) < 32 + width * height * 4:
            say('no picture of the screen')
            return []
        image = image[32:]
        rows = b''
        for y in range(0, height - 1, 2):
            row = bytearray(image[y * width * 4:(y + 1) * width * 4])
            small = bytearray(width // 2 * 3)
            for channel in range(3):
                small[channel::3] = row[2 - channel::8][:width // 2]
            rows += b'\0' + bytes(small)

        def chunk(kind, data):
            return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data) & 0xffffffff)

        png = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', width // 2, (height - 1 + 1) // 2, 8, 2, 0, 0, 0))
               + chunk(b'IDAT', zlib.compress(rows, 9)) + chunk(b'IEND', b''))
        say('PNG ' + base64.b64encode(png).decode('ascii'))
        shown = []
        for x, y, wide, high in self.new().values():
            colours = set()
            for line in range(max(y, 0), min(y + high, height), 2):
                start = (line * width + max(x, 0)) * 4
                end = (line * width + min(x + wide, width)) * 4
                colours.update(image[place:place + 3] for place in range(start, end, 8))
            shown.append((len(colours), '%dx%d with %d colours' % (wide, high, len(colours))))
        return shown


def gui(issue, url, digest, name, app, without_window='cannot tell', limit=90,
        folder='.app/Contents/MacOS', wait=90, extra=None):
    """Starts an application with a display: does it show a window? without_window is the verdict when it runs without one."""
    try:
        screen = Screen()
    except (KeyError, IndexError, EnvironmentError, struct.error) as error:
        return result(issue, 'cannot tell', 'no X server: %r' % error)
    error = fetch(url, digest, name, wait)
    if error:
        return result(issue, 'cannot tell', error)
    place = '.'
    if name.endswith('.dmg'):
        status, output = run(['hdiutil', 'attach', os.path.abspath(name)], 90)
        mounts = [line[line.index('/Volumes/'):].strip() for line in output.splitlines() if '/Volumes/' in line]
        if status != 0 or not mounts:
            return result(issue, 'cannot tell', 'hdiutil attach status %s' % status)
        place = mounts[-1]
    elif run(['/usr/bin/unzip', '-qq', '-o', name], 60)[0] not in (0, 1):
        return result(issue, 'cannot tell', 'unzip failed')
    found = [root for root, _, files in os.walk(place) if root.endswith(folder) and app in files]
    if not found:
        return result(issue, 'cannot tell', 'no executable ' + app)
    run(['/usr/bin/file', os.path.join(found[0], app)], 20)
    seen = {'since': None, 'shown': None}

    def looked():
        # The picture is taken 15 s after the first window appears, while the program still runs.
        if seen['since'] is None:
            if screen.new():
                seen['since'] = time.time()
        elif time.time() - seen['since'] > 15:
            seen['shown'] = screen.picture()
            return True
        return False

    environment = dict(os.environ, STUB_VERBOSE='1', **(extra(found[0]) if extra else {}))
    status, output = run(['./' + app], limit, cwd=found[0], env=environment, fsize=256 << 20, until=looked)
    notes = [line.strip()[:300] for line in output.splitlines()
             if 'uncaught exception' in line or 'unrecognized selector' in line] + missing(output)
    for note in notes[:5]:
        say('NOTE ' + note)
    if status == NOT_STARTED:
        return result(issue, 'cannot tell', 'the program does not start here: ' + output)
    if status is not None:
        if missing(output) and status != 0:
            return result(issue, 'reproduced', 'ends after: ' + missing(output)[0])
        if crashed(status):
            return result(issue, 'reproduced', 'crashes (status %s)%s' % (status, ', ' + notes[0] if notes else ''))
        return result(issue, 'cannot tell', 'ends by itself with status %s' % status)
    if seen['shown'] and max(seen['shown'])[0] < 5:
        return result(issue, 'cannot tell', 'its window looks blank (%s)' % max(seen['shown'])[1])
    if seen['shown'] and notes:
        return result(issue, 'cannot tell', 'shows a window, but also: ' + notes[0])
    if seen['shown']:
        return result(issue, 'not reproduced', 'runs and shows a window (%s); see the picture' % ', '.join(text for _, text in seen['shown']))
    if seen['since'] is not None:
        return result(issue, 'cannot tell', 'a window appeared, but it is gone or could not be read')
    return result(issue, without_window, 'still runs after %d s, without a window' % limit)


def issue_1350():
    return gui('1350', 'https://iterm2.com/downloads/stable/iTerm2-3_5_14.zip',
               '585bd119e4cf3a5e6bfa6f3b6afecf416f02e28f8d81a3a1e949855da058cbdd', 'iterm2.zip', 'iTerm2')


def issue_1596():
    return gui('1596', 'https://github.com/subethaedit/SubEthaEdit/releases/download/SubEthaEdit-MacFull-5.2.4/'
               'SubEthaEdit-5.2.4.zip', '11f9cce3e33988a912f9c1df085ebd0d58b65fc856dc7806041b70bcd30c5043',
               'subethaedit.zip', 'SubEthaEdit')


def issue_783():
    # A 32-bit Mono program with Carbon windows; its start script sets these variables. The first start builds a font cache.
    def variables(folder):
        top = os.path.dirname(folder)
        return {'DYLD_FALLBACK_LIBRARY_PATH': top + '/.Darwin-Fallback/:/usr/lib', 'DYLD_LIBRARY_PATH': top + '/.Darwin/',
                'MONO_PATH': top + '/.mono_path/', 'GTK2_RC_FILES': top + '/.gtkconfig/gtkrc'}
    return gui('783', 'https://downloads.sourceforge.net/project/hp-pxl-jetready/Microsoft%20Font%20Validator/FontVal-2.0.0-py.dmg',
               '55951a6075d1c13905d670437ef1193d3d721b09de9c9a52e7d708cf20711620', 'fontval.dmg', 'FontVal', limit=200,
               folder='/.bin', wait=450, extra=variables)


def issue_1687():
    name, digest = (('arm64', 'fc6fac08d87f538517d44aca0c5e7a244b67c8c4cb589bf478363a7315fd5e0d') if ARM else
                    ('intel64', 'ec01530ce69d849dd057fba8876e68ac39bf279dc28de4e9c04e4aec11fc98db'))
    return gui('1687', 'https://get.videolan.org/vlc/3.0.23/macosx/vlc-3.0.23-%s.dmg' % name, digest, 'vlc.dmg', 'VLC', without_window='reproduced')


def issue_1492():
    return gui('1492', 'https://github.com/MacDownApp/macdown/releases/download/v0.7.3/MacDown.app.zip',
               '57a0568354ee7af694e825f19f9f03b9844c6301c70ea04fb324b6efdf7fdcd0', 'macdown.zip', 'MacDown')


def main():
    if os.getcwd().endswith('/before'):
        say('SKIP: runs in the after arm only')
        return 0
    issue = sys.argv[1]
    function = globals().get('issue_' + issue)
    if function is None:
        say('unknown issue ' + issue)
        return 2
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    work = os.path.join(os.environ['HOME'], 'issue-' + issue)
    if not os.path.isdir(work):
        os.makedirs(work)
    os.chdir(work)
    signal.signal(signal.SIGALRM, lambda number, frame: out_of_time(issue))
    signal.alarm(BUDGET[issue])
    try:
        return function()
    except Exception as error:
        return result(issue, 'cannot tell', 'the test itself failed: %r' % error)


sys.exit(main())
