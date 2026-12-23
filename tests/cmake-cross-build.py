#!/usr/bin/env python3
# Host test: DARLING_CROSS_BUILD follows the target architecture, whether a toolchain file or the command line names
# it. The top-level CMakeLists.txt is used up to enable_language(ASM), so no submodule is needed.
# usage: python3 tests/cmake-cross-build.py [REPO_ROOT]     (CMAKE selects cmake)
import os
import platform
import re
import subprocess
import sys
import tempfile

CMAKE = os.environ.get('CMAKE', 'cmake')
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
HOST = 'aarch64' if platform.machine() in ('aarch64', 'arm64') else 'x86_64'
OTHER = 'x86_64' if HOST == 'aarch64' else 'aarch64'
END = 'enable_language(ASM)\n'
# No compiler is run: the machine need not be able to link for the other architecture.
FORCED = ['-DCMAKE_C_COMPILER_FORCED=ON', '-DCMAKE_CXX_COMPILER_FORCED=ON']
ENV = {k: v for k, v in os.environ.items() if k != 'CMAKE_TOOLCHAIN_FILE'}


def configure(work, name, args):
    result = subprocess.run([CMAKE, '-S', work, '-B', os.path.join(work, name)] + FORCED + args,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=ENV)
    found = re.search(r'RESULT (\S+) (\S+)', result.stdout)
    if result.returncode or not found:
        sys.exit('%s: configure failed\n%s' % (name, result.stdout))
    return found.groups()


def main():
    with open(os.path.join(ROOT, 'CMakeLists.txt')) as f:
        top, end, _ = f.read().partition(END)
    if not end:
        sys.exit('CMakeLists.txt has no ' + END)
    failures = 0
    with tempfile.TemporaryDirectory() as work:
        with open(os.path.join(work, 'CMakeLists.txt'), 'w') as f:
            f.write(top + 'message(STATUS "RESULT ${CMAKE_SYSTEM_PROCESSOR} ${DARLING_CROSS_BUILD}")\n')
        for processor in (HOST, OTHER):
            with open(os.path.join(work, processor + '.cmake'), 'w') as f:
                f.write('set(CMAKE_SYSTEM_NAME Linux)\nset(CMAKE_SYSTEM_PROCESSOR %s)\n' % processor)
        toolchain = '-DCMAKE_TOOLCHAIN_FILE=' + work + '/%s.cmake'
        for name, args, want in (
                ('default', [], 'OFF'),
                ('toolchain-host', [toolchain % HOST], 'OFF'),
                ('toolchain-other', [toolchain % OTHER], 'ON'),
                ('option-other', ['-DCMAKE_SYSTEM_PROCESSOR=' + OTHER], 'ON'),
                ('toolchain-other-off', [toolchain % OTHER, '-DDARLING_CROSS_BUILD=OFF'], 'OFF')):
            processor, got = configure(work, name, args)
            print('%s: %s: %s, DARLING_CROSS_BUILD=%s' % ('ok' if got == want else 'FAIL', name, processor, got))
            failures += got != want
    sys.exit(1 if failures else 0)


main()
