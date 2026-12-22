# hk-oldmap.py <worktree> <outdir>: the new X11HotKey.h interface over the base commit's functions.
import os, subprocess, sys
work, out = sys.argv[1:3]
old = subprocess.run(['git', '-C', work, 'show', 'd53bcb9cd:CoreGraphics/X11.backend/X11HotKey.h'],
                     capture_output=True, text=True, check=True).stdout
a = old.index('enum\n'); b = old.index('typedef enum')
c = old.index('// The modifier mask of a hot key'); d = old.index('static const unsigned x11HotKeyLockVariants')
body = old[a:b] + old[c:d]
body = body.replace('X11HotKeyModifiers', 'oldModifiers').replace('X11HotKeyMatches', 'oldMatches')
text = '#include <stdbool.h>\n#include "X11ModifierMap.h"\n' + body + '''
static unsigned X11HotKeyModifiers(bool shift, bool control, bool option, bool command) {
    return (shift ? 1 : 0) | (control ? 2 : 0) | (option ? 4 : 0) | (command ? 8 : 0);
}
static unsigned oldMask(unsigned m) { return oldModifiers(m & 1, m & 2, m & 4, m & 8); }
static bool X11HotKeyMatches(const X11ModifierMap *map, unsigned state, unsigned m) { return oldMatches(state, oldMask(m)); }
static int X11HotKeyGrabMasks(const X11ModifierMap *map, unsigned m, unsigned char masks[256]) {
    masks[0] = oldMask(m);
    return 1;
}
static unsigned X11HotKeyLockMask(const X11ModifierMap *map) { return LockMask | Mod2Mask; }
'''
os.makedirs(out + '/tests', exist_ok=True)
os.makedirs(out + '/CoreGraphics/X11.backend', exist_ok=True)
open(out + '/CoreGraphics/X11.backend/X11HotKey.h', 'w').write(text)
open(out + '/CoreGraphics/X11.backend/X11ModifierMap.h', 'w').write(open(work + '/CoreGraphics/X11.backend/X11ModifierMap.h').read())
for name in ('x11-hotkey-modmap.c', 'x11-hotkey-modmap.sh'):
    path = out + '/tests/' + name
    open(path, 'w').write(open(work + '/tests/' + name).read())
    os.chmod(path, 0o755)
