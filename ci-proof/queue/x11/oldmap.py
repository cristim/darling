# oldmap.py <worktree> <outdir>: the X11ModifierMap.h interface over the base commit's own functions, so that the
# new test runs against the old behaviour.
import os, subprocess, sys
work, out = sys.argv[1:3]
old = subprocess.run(['git', '-C', work, 'show', '53290f09a:CoreGraphics/X11.backend/CGSX11Keyboard.m'],
                     capture_output=True, text=True, check=True).stdout
def cut(start):
    a = old.index(start)
    return old[a:old.index('\n}\n', a) + 3]
new = open(work + '/CoreGraphics/X11.backend/X11ModifierMap.h').read()
enum = new[new.index('// The modifiers as macOS'):new.index('static inline unsigned X11ModifierForKeysym')]
held = new[new.index('// The modifier keys held down by X key code'):new.index('// The virtual key code and bits a held')]
names = ['Shift', 'Control', 'AlphaShift', 'Command', 'Alternate', 'SecondaryFn']
values = ['Shift', 'Control', 'CapsLock', 'Command', 'Option', 'ThirdLevel']
keys = ['Shift', 'RightShift', 'Control', 'RightControl', 'Option', 'RightOption', 'Command', 'Function', 'CapsLock',
        'ANSI_KeypadClear']
text = '#include <X11/Xlib.h>\n#include <X11/keysym.h>\n#include <stdint.h>\n#include <string.h>\n' + enum + held
text += ''.join('#define kCGEventFlagMask%s X11Modifier%s\n' % p for p in zip(names, values))
text += ''.join('#define kVK_%s %d\n' % (k, i) for i, k in enumerate(keys))
text += '#define BOOL int\n#define YES 1\n#define NO 0\n'
text += cut('static uint64_t flagsForState')
text += old[old.index('typedef struct {\n    int keyCode;'):old.index('static ModifierKey modifierKeyForKeysym')]
text += cut('static ModifierKey modifierKeyForKeysym') + cut('static unsigned int stateAfterKeyEvent')
text += '''
static Bool X11ModifierKeyToggles(KeySym symbol, unsigned mask) { return symbol == XK_Caps_Lock; }
static unsigned X11ModifiersForState(const X11ModifierMap *map, unsigned state) { return flagsForState(state); }
static void X11ModifierMapBuild(X11ModifierMap *map, const XModifierKeymap *keymap, X11KeysymLookup lookup, void *c) {
    memset(map, 0, sizeof(*map));
    for (int bit = 0; bit < 8; bit++) {
        map->meaning[bit] = flagsForState(1u << bit);
        for (int i = 0; i < keymap->max_keypermod; i++)
            map->keyMask[keymap->modifiermap[bit * keymap->max_keypermod + i]] |= 1 << bit;
    }
    map->keyMask[0] = 0;
}
static unsigned X11ModifierMaskForKey(const X11ModifierMap *map, unsigned code, KeySym symbol) {
    return modifierKeyForKeysym(symbol).xMask;
}
static Bool X11HeldModifiersFind(const X11HeldModifiers *h, unsigned code, int *key, unsigned *mask) { return False; }
static unsigned X11StateAfterModifierKey(X11HeldModifiers *held, unsigned code, int virtualKey, unsigned mask,
                                         Bool toggle, Bool pressed, unsigned state) {
    ModifierKey key = {virtualKey, mask, toggle};
    unsigned after = stateAfterKeyEvent(&key, state, pressed);
    if (toggle)
        return after;
    if (pressed) {
        X11HeldModifiersHold(held, code, virtualKey, mask);
        return after;
    }
    X11HeldModifiersRelease(held, code);
    unsigned others = 0;
    for (unsigned i = 0; i < 256; i++)
        others |= held->mask[i];
    return after | (others & mask);
}
'''
os.makedirs(out + '/tests', exist_ok=True)
os.makedirs(out + '/CoreGraphics/X11.backend', exist_ok=True)
open(out + '/CoreGraphics/X11.backend/X11ModifierMap.h', 'w').write(text)
for name in ('x11-modifier-map.c', 'x11-modifier-map.sh'):
    path = out + '/tests/' + name
    open(path, 'w').write(open(work + '/tests/' + name).read())
    os.chmod(path, 0o755)
