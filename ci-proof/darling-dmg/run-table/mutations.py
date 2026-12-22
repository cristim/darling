# mutations.py <tree> <build>: each fault put into the decoder or readRun must fail DMGRunTableTest.
import subprocess, sys
tree, build, git = sys.argv[1:4]
disk, part = tree + '/src/DMGDisk.cpp', tree + '/src/DMGPartition.cpp'
push = 'output.push_back(uint8_t(bits >> bitCount));'
cut = 'if (output.size() < 1024) output.push_back(uint8_t(bits >> bitCount));'
check = '(data.size() - sizeof(BLKXTable)) / sizeof(BLKXRun) >= be(table->blocksRunCount)'
M = [
    ('stops at a tab', [(disk, "else if (c == '=')", "else if (c == '=' || c == '\\t')")]),
    ('truncates the table', [(disk, push, cut)]),
    ('truncates and accepts the short table', [(disk, push, cut), (disk, check, 'true')]),
    ('answers 0 for an unknown run', [(part, 'throw io_error(message);', 'return 0;')]),
    ('LZMA not named', [(part, 'case RunType::LZMA:', 'case RunType(0x12345678):')]),
]
good = {p: open(p).read() for p in (disk, part)}


def decoder(source):
    start = source.index('bool DMGDisk::base64Decode(')
    return source[start:source.index('\n}\n', start) + 3]


failed = []
for name, edits in M:
    text = dict(good)
    for path, old, new in edits:
        if text[path].count(old) != 1:
            print('BAD PATTERN', name)
            failed.append(name)
            break
        text[path] = text[path].replace(old, new)
    else:
        for path in good:
            open(path, 'w').write(text[path])
        b = subprocess.run(['cmake', '--build', build, '--target', 'DMGRunTableTest', '-j4'], capture_output=True, text=True)
        if b.returncode:
            print('BUILD FAILED', name, b.stderr[-300:])
            failed.append(name)
        else:
            r = subprocess.run(['ctest', '--test-dir', build, '-R', 'DMGRunTable', '--timeout', '60', '--output-on-failure'],
                               capture_output=True, text=True, timeout=300)
            lines = r.stdout.splitlines()
            why = [l[:110] for l in lines if 'FAIL:' in l or 'ERROR:' in l or 'Timeout' in l][:2] or lines[-4:]
            print('caught ' if r.returncode else 'SURVIVED', name, why if r.returncode else '', flush=True)
            if not r.returncode:
                failed.append(name)
    for path in good:
        open(path, 'w').write(good[path])
# The decoder which the report of darling#960 was made with, on this host's OpenSSL (Darling used LibreSSL)
old = subprocess.check_output(['git', '--git-dir=' + git, 'show', '34d3a346:src/DMGDisk.cpp'], text=True)
include = '#include "DMGDisk.h"\n'
# Information only, not a mutation which has to be caught: whether that decoder loses anything depends on the library
open(disk, 'w').write(good[disk].replace(include, include + '#include <openssl/bio.h>\n#include <openssl/evp.h>\n')
                      .replace(decoder(good[disk]), decoder(old)))
b = subprocess.run(['cmake', '--build', build, '--target', 'DMGRunTableTest', '-j4'], capture_output=True, text=True)
if b.returncode:
    print('INFO the decoder of 34d3a346 does not build', b.stderr[-300:])
else:
    r = subprocess.run(['ctest', '--test-dir', build, '-R', 'DMGRunTable', '--timeout', '60', '--output-on-failure'],
                       capture_output=True, text=True, timeout=300)
    print('INFO with the decoder of 34d3a346 the test', 'fails' if r.returncode else 'passes')
open(disk, 'w').write(good[disk])
sys.exit(1 if failed else 0)
