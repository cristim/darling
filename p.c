#include <X11/Xlib.h>
#include <X11/Xatom.h>
#include <X11/Xutil.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
static Display *d;
static void turn(int ms, Window w)
{
    for (int i = 0; i < ms / 10; i++) {
        while (XPending(d)) {
            XEvent e;
            XNextEvent(d, &e);
            if (e.xany.window != w) continue;
            if (e.type == PropertyNotify) {
                char *n = XGetAtomName(d, e.xproperty.atom);
                if (strstr(n, "STATE")) printf("    event: %s %s\n", n, e.xproperty.state == PropertyDelete ? "deleted" : "set");
                XFree(n);
            } else if (e.type == MapNotify) puts("    event: map");
            else if (e.type == UnmapNotify) puts("    event: unmap");
            else if (e.type == ReparentNotify) puts("    event: reparent");
        }
        usleep(10000);
    }
}
static void show(const char *what, Window w)
{
    XWindowAttributes a;
    XGetWindowAttributes(d, w, &a);
    printf("%s: %s", what, a.map_state == IsViewable ? "viewable" : a.map_state == IsUnmapped ? "unmapped" : "unviewable");
    Atom t; int f; unsigned long n, l; unsigned char *p = NULL;
    XGetWindowProperty(d, w, XInternAtom(d, "WM_STATE", 0), 0, 2, 0, AnyPropertyType, &t, &f, &n, &l, &p);
    printf(", WM_STATE %ld", n ? ((long *)p)[0] : -1L);
    if (p) XFree(p);
    p = NULL;
    XGetWindowProperty(d, w, XInternAtom(d, "_NET_WM_STATE", 0), 0, 99, 0, XA_ATOM, &t, &f, &n, &l, &p);
    printf(", states:");
    for (unsigned long i = 0; i < n; i++) printf(" %s", XGetAtomName(d, ((Atom *)p)[i]));
    puts("");
    fflush(stdout);
}
static Window make(const char *n)
{
    Window w = XCreateSimpleWindow(d, DefaultRootWindow(d), 100, 100, 300, 200, 0, 0, 0xffffff);
    XSelectInput(d, w, PropertyChangeMask | StructureNotifyMask);
    XStoreName(d, w, n);
    return w;
}
int main(void)
{
    d = XOpenDisplay(NULL);
    for (int withdraw = 0; withdraw < 2; withdraw++)
        for (int raise = 0; raise < 2; raise++) {
            printf("== %s, %s\n", withdraw ? "XWithdrawWindow" : "XUnmapWindow", raise ? "XMapRaised" : "XMapWindow");
            Window a = make("a"), b = make("b");
            XMapRaised(d, a); turn(700, a); show("mapped", a);
            XIconifyWindow(d, a, DefaultScreen(d)); turn(700, a); show("iconified", a);
            XMapRaised(d, b); turn(100, a);
            if (withdraw) XWithdrawWindow(d, a, DefaultScreen(d)); else XUnmapWindow(d, a);
            turn(700, a); show("taken off", a);
            if (raise) XMapRaised(d, a); else XMapWindow(d, a);
            turn(1000, a); show("mapped again", a);
            XMapRaised(d, a); turn(700, a); show("and once more", a);
            XDestroyWindow(d, a); XDestroyWindow(d, b); turn(300, a);
        }
    return 0;
}
