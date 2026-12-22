# Evaluates the flag-writing statements of darling-Libc's CMakeLists.txt, as they are, in a small project,
# at origin/HEAD and at HEAD: with spaces base must split and the fix must not; without them both agree.
import json, os, re, subprocess, sys, tempfile
repo, out = sys.argv[1], sys.argv[2]
def statements(rev):
    text = subprocess.check_output(['git', '-C', repo, 'show', rev + ':CMakeLists.txt'], universal_newlines=True)
    found = [re.search(p, text).group(0) for p in (r'set\(CMAKE_C_FLAGS "\$\{CMAKE_C_FLAGS\} -include [^\n]*',
             r'COMPILE_FLAGS " -B [^\n]*?(?=\)\n)', r'"[^\n]*-alias_list,\$\{CMAKE_CURRENT_SOURCE_DIR\}[^\n]*"(?=\n\))')]
    return found
def include_lines(rev):
    """Every uncommented line of any CMakeLists.txt that force-includes a file by a path of the tree."""
    r = subprocess.check_output(['git', '-C', repo, 'grep', '-h', '-E', '-e', r'-include \\?"?\$\{CMAKE_CURRENT_SOURCE_DIR\}', rev, '--', '*CMakeLists.txt'], universal_newlines=True)
    return [l.strip() for l in r.splitlines() if not l.lstrip().startswith('#')]
def record(rev, src, generator):
    include, compile_flags, link_flag = statements(rev)
    subdirs = [l for l in include_lines(rev) if 'weak_reference' not in l]
    if len(subdirs) != 15:
        sys.exit('UNEXPECTED: %d subdirectory -include lines at %s' % (len(subdirs), rev))
    sources = [m.group(1) for m in (re.match(r'SET_SOURCE_FILES_PROPERTIES\((\S+)', l) for l in subdirs) if m]
    build = src + '/build'
    os.makedirs(build)
    os.makedirs(src + '/FreeBSD')
    for name in sources:
        open(src + '/' + name, 'w').close()
    with open(build + '/record', 'w') as f:
        f.write('#!/usr/bin/env python3\nimport json,sys\nopen(%r,"a").write(json.dumps(sys.argv[2:])+"\\n")\nopen(sys.argv[1],"w").close()\n' % (build + '/log'))
    os.chmod(build + '/record', 0o755)
    project = '''cmake_minimum_required(VERSION 3.13)
project(t C)
set(rec "\\"${CMAKE_BINARY_DIR}/record\\"")
set(CMAKE_C_COMPILE_OBJECT "${rec} <OBJECT> <FLAGS>")
set(CMAKE_C_CREATE_SHARED_LIBRARY "${rec} <TARGET> <LINK_FLAGS>")
''' + include + '''
''' + '\n'.join(subdirs) + '''
add_library(x SHARED a.c ''' + ' '.join(sources) + ''')
set_property(TARGET x APPEND_STRING PROPERTY ''' + compile_flags + ''')
set_target_properties(x PROPERTIES LINK_FLAGS ''' + link_flag + ''')
'''
    open(src + '/CMakeLists.txt', 'w').write(project)
    open(src + '/a.c', 'w').close()
    for command in (['cmake', '-G', generator, '-S', src, '-B', build], ['cmake', '--build', build]):
        r = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, universal_newlines=True)
        if r.returncode:
            sys.exit('UNEXPECTED: %s\n%s' % (command, r.stdout[-2000:]))
    return sorted([a.replace(src, '@SRC@') for a in json.loads(l)] for l in open(build + '/log'))
def whole(calls):
    args = [a for c in calls for a in c]
    paths = [args[i + 1] for i, a in enumerate(args[:-1]) if a == '-include' and args[i + 1] not in ('__dirent.h', 'stdbool.h')]
    return (len(paths) > 15 and all(p.startswith('@SRC@/') and p.endswith('.h') for p in paths)
            and any(a.startswith('@SRC@/build/src/external') and a.endswith('misc/') for a in args)
            and any(a.startswith('-Wl,-alias_list,@SRC@/') and a.endswith('alias.list') for a in args))
with tempfile.TemporaryDirectory(dir=out) as tmp:
    assert ' ' not in tmp
    for n, generator in enumerate(('Unix Makefiles', 'Ninja')):
        plain = [record(rev, tmp + '/plain%d%d' % (n, i), generator) for i, rev in enumerate(('87adbbb', 'HEAD'))]
        spaced = [record(rev, tmp + '/dar ling %d%d' % (n, i), generator) for i, rev in enumerate(('87adbbb', 'HEAD'))]
        if plain[0] != plain[1] or not whole(plain[0]):
            sys.exit('UNEXPECTED: %s without spaces %r %r' % (generator, plain[0][:2], plain[1][:2]))
        if whole(spaced[0]) or not whole(spaced[1]):
            sys.exit('UNEXPECTED: %s with spaces %r %r' % (generator, spaced[0][:2], spaced[1][:2]))
        print('%s: base splits, fixed keeps the paths whole, without spaces both agree' % generator)
print('LIBC-OK')
