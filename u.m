// u CASE: what CGSEventIsAppUnresponsive answers. Prints only numbers.
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <spawn.h>
typedef unsigned long (*F)(int, const ProcessSerialNumber *);
extern char **environ;
static F f; static int c;
static void ask(const char *w, const ProcessSerialNumber *p) { unsigned long r = f(c, p); printf("%s: %#lx low byte %d\n", w, r, (int)(r & 0xff)); }
int main(int n, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int k = atoi(v[1]);
	if (k == 100 || k == 101) { // an application: 100 answers events, 101 blocks its main thread after 1 s
		[NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
		if (k == 101) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ sleep(60); }); [NSApp run]; return 0; }
	f = (F)dlsym(RTLD_DEFAULT, "CGSEventIsAppUnresponsive"); int (*m)(void) = dlsym(RTLD_DEFAULT, "CGSMainConnectionID"); printf("function %d connection %d\n", !!f, !!m); if (!f || !m) return 0; c = m();
	ProcessSerialNumber p = { 0, 0 };
	if (k == 0) { GetCurrentProcess(&p); ask("own process", &p); }
	if (k == 1) ask("zero number", &p);
	if (k == 2) { p.lowLongOfPSN = 0x7ffffff0; ask("unknown number", &p); }
	if (k == 3) ask("NULL", NULL);
	if (k == 4 || k == 5) { pid_t q; char *a[] = { v[0], k == 4 ? "100" : "101", NULL }; posix_spawn(&q, v[0], NULL, NULL, a, environ); sleep(4); OSStatus e = GetProcessForPID(q, &p); printf("child status %d\n", (int)e); ask("child at 4 s", &p);
		for (int i = 0; i < 6; i++) { CGEventRef d = CGEventCreateKeyboardEvent(NULL, 0, i % 2 == 0); CGEventPostToPid(q, d); CGEventRef o = CGEventCreateMouseEvent(NULL, i % 2 ? kCGEventLeftMouseUp : kCGEventLeftMouseDown, CGPointMake(250, CGDisplayPixelsHigh(CGMainDisplayID()) - 200), 0); CGEventPostToPid(q, o); CGEventPost(kCGHIDEventTap, o); sleep(1); }
		ask("child after events", &p); sleep(5); ask("child 5 s later", &p); kill(q, SIGKILL); sleep(1); ask("dead child", &p); }
	return 0; } }
