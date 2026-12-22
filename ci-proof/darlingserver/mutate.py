import sys
path, name = sys.argv[1], sys.argv[2]
s = open(path).read()
start = s.index('static bool overlayIsUsable(int mergedFd) {')
end = s.index('\n};\n', start)
body = s[start:end]
def sub(old, new):
    assert body.count(old) == 1, (name, old)
    return body.replace(old, new)
if name == 'no-check':
    body = sub('struct statvfs st;', 'return true;\n\tstruct statvfs st;')
elif name == 'statvfs-error':
    body = sub('Cannot check the overlay: %s\\n", strerror(errno));\n\t\treturn false;', 'Cannot check the overlay: %s\\n", strerror(errno));\n\t\treturn true;')
elif name == 'read-only':
    body = sub('st.f_flag & ST_RDONLY', 'false')
elif name == 'open-error':
    body = sub('if (procFd < 0) {', 'if (false) {')
elif name == 'follow-link':
    body = sub(' | O_NOFOLLOW', '')
elif name == 'leak':
    body = sub('close(procFd);', '')
else:
    sys.exit('unknown mutation')
open(path, 'w').write(s[:start] + body + s[end:])
