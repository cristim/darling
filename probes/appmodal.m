#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
static SEL app, plain;
static int ask(SEL s) { return [NSApp respondsToSelector:s] ? ((BOOL (*)(id, SEL))objc_msgSend)(NSApp, s) : -1; }
static void show(const char *what) { printf("%s: _isRunningAppModal %d, _isRunningModal %d, modalWindow %s\n", what, ask(app), ask(plain), [NSApp modalWindow] ? "set" : "nil"); fflush(stdout); }
static NSWindow *window(void) { NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [w setReleasedWhenClosed:NO]; return w; }
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
@interface Later : NSObject @end
@implementation Later
- (void)inModal:(id)x { show("inside runModalForWindow:"); [NSApp stopModal]; }
@end
int main(void) {
	@autoreleasepool {
		[NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
		app = sel_registerName("_isRunningAppModal"); plain = sel_registerName("_isRunningModal");
		for (int i = 0; i < 2; i++) { SEL s = i ? plain : app; Method m = class_getInstanceMethod([NSApplication class], s); printf("%s: %s, types %s\n", sel_getName(s), m ? "found" : "missing", m ? method_getTypeEncoding(m) : "-"); }
		show("outside");
		NSWindow *w = window(), *second = window();
		NSModalSession a = [NSApp beginModalSessionForWindow:w]; show("after begin");
		[NSApp runModalSession:a]; show("after one run");
		NSModalSession b = [NSApp beginModalSessionForWindow:second]; show("nested begin"); [NSApp runModalSession:b];
		[NSApp endModalSession:b]; show("nested end");
		[NSApp stopModal]; show("after stopModal"); [NSApp runModalSession:a]; show("after the run that stops");
		[NSApp endModalSession:a]; show("after end"); [w orderOut:nil]; [second orderOut:nil];
		[[Later new] performSelector:@selector(inModal:) withObject:nil afterDelay:0.3 inModes:@[NSModalPanelRunLoopMode]];
		[NSApp runModalForWindow:w]; show("after runModalForWindow:"); [w orderOut:nil];
		NSWindow *parent = window(), *sheet = window(); [parent makeKeyAndOrderFront:nil]; spin(0.5);
		[parent beginSheet:sheet completionHandler:^(NSModalResponse r) { }]; spin(1.5);
		printf("sheet attached %d\n", [parent attachedSheet] == sheet); show("with a sheet");
		NSModalSession c = [NSApp beginModalSessionForWindow:w]; show("a sheet and a session"); [NSApp endModalSession:c];
		[parent endSheet:sheet]; spin(1); show("after the sheet");
	}
	return 0;
}
