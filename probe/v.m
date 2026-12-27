// v.m CASE: constants and functions of VoiceShortcutClient that Shortcuts imports. Prints numbers, kinds, lengths and which guess is equal, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <malloc/malloc.h>
static void *m; static void *S(const char *n) { return dlsym(m, n); }
static NSString *join(NSArray *w, NSString *by, BOOL lower) { NSString *s = [w componentsJoinedByString:by]; return lower ? s.lowercaseString : s; }
static BOOL safe(const void *a, void *b, size_t n) { mach_vm_size_t got = 0; return mach_vm_read_overwrite(mach_task_self(), (mach_vm_address_t)a, n, (mach_vm_address_t)b, &got) == KERN_SUCCESS && got == n; }
// a C string: its length and whether a guess is equal, read with the kernel so that a wrong idea cannot crash
static void ctext(const char *what, const void *a, NSArray *g) { char b[128] = { 0 }; size_t n = 0; while (n < 127 && safe((const char *)a + n, b + n, 1) && b[n]) n++; BOOL plain = n > 0 && n < 127; for (size_t i = 0; i < n; i++) if ((unsigned char)b[i] < 32 || (unsigned char)b[i] > 126) plain = NO; printf(" %s: %s", what, plain ? "a C string" : "no C string"); if (plain) { printf(" of length %zu", n); for (NSString *x in g) if (!strcmp(x.UTF8String, b)) printf(" [equal to %s]", x.UTF8String); } }
static int number, wanted; static void text(const char *n, NSString *shortName, NSArray *more) { if (number++ != wanted) return; NSString **p = S(n), *s = nil;
	NSMutableArray *w = [NSMutableArray array]; for (NSUInteger i = 0; i < shortName.length; i++) { NSString *c = [shortName substringWithRange:NSMakeRange(i, 1)]; if ([c isEqual:c.uppercaseString] || !w.count) [w addObject:c]; else [w replaceObjectAtIndex:w.count - 1 withObject:[w.lastObject stringByAppendingString:c]]; }
	NSString *camel = [[shortName substringToIndex:1].lowercaseString stringByAppendingString:[shortName substringFromIndex:1]]; NSMutableArray *g = [NSMutableArray arrayWithObjects:@(n), shortName, camel, join(w, @"-", YES), join(w, @"_", YES), join(w, @" ", YES), join(w, @" ", NO), join(w, @"", YES), join(w, @".", YES), nil]; [g addObjectsFromArray:more];
	NSArray *u = [NSOrderedSet orderedSetWithArray:g].array; if (!strncmp(n, "WFLog", 5)) { void *t = NULL; safe(p, &t, 8); printf("%s:", n); ctext("points to", t, u); puts(""); return; }
	s = *p; printf("%s: length %lu", n, (unsigned long)s.length); for (NSString *x in [NSOrderedSet orderedSetWithArray:g]) if ([s isEqual:x]) printf(" [equal to %s]", x.UTF8String); puts(""); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); m = dlopen("/System/Library/PrivateFrameworks/VoiceShortcutClient.framework/VoiceShortcutClient", RTLD_NOW); if (!m) { puts("not opened"); return 1; }
	wanted = 11; { 
		text("WFLogSubsystem", @"Shortcuts", @[ @"com.apple.shortcuts", @"com.apple.Shortcuts", @"com.apple.siri.shortcuts", @"com.apple.siri", @"com.apple.VoiceShortcutClient" ]);
		for (NSString *x in @[ @"AutomatorMigration", @"Editor", @"Folders", @"General", @"RunningState", @"Security", @"Triggers", @"WorkflowExecution" ]) text([@"WFLogCategory" stringByAppendingString:x].UTF8String, x, @[]);
		for (NSString *x in @[ @"DockMenu", @"Handoff", @"KeyboardShortcut", @"MyWorkflows", @"RunButton" ]) text([@"WFWorkflowRunSource" stringByAppendingString:x].UTF8String, x, @[ [@"RunSource" stringByAppendingString:x], [@"WorkflowRunSource" stringByAppendingString:x], @"dock", @"hotkey", @"library", @"keyboard", @"shortcut", @"editor", @"button", @"shortcuts", @"my-shortcuts", @"MyShortcuts", @"dockmenu" ]);
		for (NSString *x in @[ @"MenuBar", @"QuickActions", @"ReceivesInputFromSearch", @"ReceivesOnScreenContent", @"ShareSheet", @"Watch" ]) text([@"WFWorkflowType" stringByAppendingString:x].UTF8String, x, @[ @"ActionExtension", @"WatchKit", @"Search", @"Spotlight", @"OnScreenContent", @"NCWidget", @"QuickAction", @"WFWorkflowTypeShowInSearch", @"ShowInSearch" ]); }
	return 0; } }
