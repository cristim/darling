// caps-probe <nolock|move|both|ctrl>: what the server's state is after Caps Lock is pressed and released through XTest.
// "nolock" first takes Caps_Lock out of Lock (xmodmap -e 'remove lock = Caps_Lock'), "move" also puts it in Control,
// "both" only puts it in Control (a server may refuse that with BadValue); in all three the server should still lock Lock and nothing else. "ctrl" expects
// setxkbmap -option caps:ctrl_modifier to be in effect. Run by caps.sh on its own Xvfb only.
#include <stdio.h>
#include <string.h>
#include <X11/XKBlib.h>
#include <X11/Xlib.h>
#include <X11/extensions/XTest.h>
#include <X11/keysym.h>

static Display *display;
static int failures;
static int protocolError;

static int onError(Display *source, XErrorEvent *event) {
    (void) source;
    protocolError = event->error_code;
    return 0;
}

static void step(KeyCode code, Bool press, unsigned wanted, const char *what) {
    XTestFakeKeyEvent(display, code, press, 0);
    XSync(display, False);
    XkbStateRec state;
    if (XkbGetState(display, XkbUseCoreKbd, &state) != Success) {
        printf("FAIL: %s: XkbGetState\n", what);
        failures++;
        return;
    }
    printf("%s %s: mods 0x%x, want 0x%x\n", state.mods == wanted ? "ok  " : "FAIL", what, state.mods, wanted);
    failures += state.mods != wanted;
}

int main(int argc, char **argv) {
    if (argc != 2 || (strcmp(argv[1], "nolock") != 0 && strcmp(argv[1], "move") != 0 &&
                      strcmp(argv[1], "both") != 0 && strcmp(argv[1], "ctrl") != 0))
        return 2;
    display = XOpenDisplay(NULL);
    if (display == NULL) {
        printf("FAIL: no display\n");
        return 1;
    }
    KeyCode caps = XKeysymToKeycode(display, XK_Caps_Lock);
    if (caps == 0) {
        printf("FAIL: no Caps_Lock key\n");
        return 1;
    }
    if (strcmp(argv[1], "ctrl") != 0) {
        XModifierKeymap *map = XGetModifierMapping(display);
        if (strcmp(argv[1], "both") != 0) {
            for (int i = 0; i < map->max_keypermod; i++)
                map->modifiermap[LockMapIndex * map->max_keypermod + i] = 0;
        }
        if (strcmp(argv[1], "nolock") != 0)
            map = XInsertModifiermapEntry(map, caps, ControlMapIndex);
        XSetErrorHandler(onError);
        int status = XSetModifierMapping(display, map);
        XSync(display, False);
        if (protocolError == BadValue && strcmp(argv[1], "both") == 0) {
            printf("n/a both: the server refuses a key in two modifiers (BadValue), so xmodmap cannot make this case\n");
            return 0;
        }
        if (protocolError != 0 || status != MappingSuccess) {
            printf("FAIL: XSetModifierMapping (X error %d)\n", protocolError);
            return 1;
        }
        XFreeModifiermap(map);
        XSync(display, False);
        step(caps, True, LockMask, "first press");
        step(caps, False, LockMask, "first release");
        step(caps, True, LockMask, "second press");
        step(caps, False, 0, "second release");
    } else {
        step(caps, True, ControlMask, "press");
        step(caps, False, 0, "release");
    }
    XCloseDisplay(display);
    return failures != 0;
}
