import sys
root, name = sys.argv[1], sys.argv[2]
mode = root + '/src/startup/launcher-mode.c'
launcher = root + '/src/startup/darling.c'
log = 'return lstat(path, &st) == 0 || errno != ENOENT;'
copy_only = 'if (g_prefixWasUsed && next != NULL && strcmp(next, "copy") == 0)'
warn = 'if (g_prefixWasUsed)\n'
# file, old, new, which occurrence of old, how many there are
table = {
    'no-log': (mode, log, 'return lstat(path, &st) != 0 && errno != ENOENT;', 0, 1),
    'log-error': (mode, log, 'return lstat(path, &st) == 0;', 0, 1),
    'no-guard': (launcher, copy_only, 'if (false)', 0, 1),
    'refuse-fuse': (launcher, copy_only, 'if (g_prefixWasUsed && next != NULL)', 0, 1),
    'refuse-new': (launcher, copy_only, 'if (next != NULL && strcmp(next, "copy") == 0)', 0, 1),
    'no-warning-stop': (launcher, warn, 'if (false)\n', 0, 2),
    'no-warning-question': (launcher, warn, 'if (false)\n', 1, 2),
    'warning-always': (launcher, warn, 'if (true)\n', 1, 2),
}
path, old, new, index, count = table[name]
text = open(path).read()
assert text.count(old) == count, name
parts = text.split(old)
open(path, 'w').write(old.join(parts[:index + 1]) + new + old.join(parts[index + 1:]))
