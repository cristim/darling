# collect.py BUILD DIST: copies the changed frameworks (layout from the generated install scripts) and test programs into DIST
import glob, hashlib, os, re, shutil, subprocess, sys
build, dist = map(os.path.abspath, sys.argv[1:3])
PR = {'WeatherKit': '6214', 'ActivityKit': '6217', 'CoreSpotlight': '6236', 'RemindersAppIntents': '6237',
      'AudioToolbox': '6244', 'AVKit': '6244', 'CoreMedia': '6244', 'ImageIO': '6244', 'StoreKit': '6244',
      'FileProvider': '6269', 'MapsIntelligence': '6269', 'MapsSync': '6269', 'TeaTemplate': '6269',
      'TeaSettings': '6235', 'TeaFoundation': '6299,6313', 'TeaCharts': '6313', 'StocksCore': '6288,6320',
      'StocksPersonalization': '6288,6320', 'StocksAnalytics': '6288,6320',
      'GroupActivities': 'swift#378', 'Charts': 'swift#381'}
TESTS = {'weatherkit_swift': '6214', 'activitykit_swift': '6217', 'test_corespotlight': '6236', 'corespotlight': '6236',
         'remindersappintents': '6237', 'imageio': '6244', 'coremedia': '6244', 'audiotoolbox': '6244', 'avkit': '6244',
         'storekit': '6244', 'fileprovider': '6269', 'mapsintelligence': '6269', 'private_stub_mapssync': '6269',
         'teatemplate': '6269', 'teasettings': '6235', 'teafoundation_charts': '6313', 'teafoundation': '6299,6313',
         'stocks': '6288,6320', 'group_activities': 'swift#378', 'swiftui_gui_charts': 'swift#381'}
names = '|'.join(PR)
want = re.compile(rf'(?:^|/)(?:Frameworks|PrivateFrameworks)/({names})\.framework(?:/|$)|^usr/lib/swift/libswift({names})\.dylib$')
owner = {}
missing = []

def place(rel):
    m = want.search(rel)
    if not m or re.search(r'/(Headers|PrivateHeaders|Modules)(/|$)', rel):
        return None
    owner[rel] = PR[m[1] or m[2]]
    out = os.path.join(dist, rel)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    return out

def below(path):
    return path.split('libexec/darling/', 1)[1] if 'libexec/darling/' in path else None

for script in glob.glob(build + '/**/cmake_install.cmake', recursive=True):
    text = open(script, errors='replace').read()
    for m in re.finditer(r'file\(INSTALL DESTINATION "([^"]*)" TYPE (\w+)([^)]*?)\)', text, re.S):
        dest, kind, rest = below(m[1] + '/'), m[2], m[3]
        if dest is None or ' FILES ' not in ' ' + ' '.join(rest.split()) + ' ':
            continue
        head, tail = re.split(r'\bFILES\b', rest, maxsplit=1)
        rename = re.search(r'RENAME "([^"]*)"', head)
        for src in re.findall(r'"([^"]*)"', tail):
            rel = os.path.normpath(dest + (rename[1] if rename else os.path.basename(src)))
            out = place(rel)
            if not out:
                continue
            if os.path.isdir(src):
                shutil.copytree(src, out, symlinks=True, dirs_exist_ok=True)
            elif os.path.exists(src):
                shutil.copy2(src, out, follow_symlinks=True)
            else:
                missing.append(rel)
    for m in re.finditer(r'create_symlink "([^"]*)" "\$\{_symlink_dir\}/([^"]*)"', text):
        d = re.findall(r'set\(_symlink_dir "\$ENV\{DESTDIR\}([^"]*)"\)', text[:m.start()])
        dest = below(d[-1] + '/') if d else None
        if dest is None:
            continue
        rel = os.path.normpath(dest + m[2])
        out = place(rel)
        if out:
            if os.path.islink(out):
                os.unlink(out)
            os.symlink(m[1], out)

for target in open('tests.list').read().split():
    found = [f for f in glob.glob(build + '/**/' + target, recursive=True) if os.path.isfile(f) and 'CMakeFiles' not in f]
    key = max((k for k in TESTS if target.startswith(k)), key=len)
    if not found:
        missing.append('tests/' + target)
        continue
    os.makedirs(dist + '/tests', exist_ok=True)
    shutil.copy2(found[0], f'{dist}/tests/{target}')
    owner['tests/' + target] = TESTS[key]

rows = []
for rel, pr in sorted(owner.items()):
    f = os.path.join(dist, rel)
    if os.path.islink(f) or not os.path.isfile(f):
        continue
    if open(f, 'rb').read(4) in (b'\xca\xfe\xba\xbe', b'\xca\xfe\xba\xbf'):
        archs = subprocess.run(['llvm-lipo', '-archs', f], capture_output=True, text=True, check=True).stdout.split()
        if 'arm64' in archs:
            mode = os.stat(f).st_mode
            subprocess.run(['llvm-lipo', '-thin', 'arm64', f, '-output', f + '.thin'], check=True)
            os.replace(f + '.thin', f)
            os.chmod(f, mode)
        else:
            print('NO arm64 slice:', rel, archs)
    data = open(f, 'rb').read()
    rows.append(f'{rel}\t{len(data)}\t{hashlib.sha256(data).hexdigest()}\t{pr}\n')
open(dist + '/MANIFEST.tsv', 'w').write(''.join(rows))
print(len(rows), 'files')
print('MISSING:', *sorted(set(missing)), sep='\n  ')
