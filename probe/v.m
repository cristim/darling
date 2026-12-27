// v.m CASE: constants and functions of ContentKit that Shortcuts imports. Prints numbers, kinds, lengths and which guess is equal, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <mach-o/getsect.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <malloc/malloc.h>
static void *m; static void *S(const char *n) { return dlsym(m, n); }
static NSString *join(NSArray *w, NSString *by, BOOL lower) { NSString *s = [w componentsJoinedByString:by]; return lower ? s.lowercaseString : s; }
static BOOL safe(const void *a, void *b, size_t n) { mach_vm_size_t got = 0; return mach_vm_read_overwrite(mach_task_self(), (mach_vm_address_t)a, n, (mach_vm_address_t)b, &got) == KERN_SUCCESS && got == n; }
// a C string: its length and whether a guess is equal, read with the kernel so that a wrong idea cannot crash
static void ctext(const char *what, const void *a, NSArray *g) { char b[128] = { 0 }; size_t n = 0; while (n < 127 && safe((const char *)a + n, b + n, 1) && b[n]) n++; BOOL plain = n > 0 && n < 127; for (size_t i = 0; i < n; i++) if ((unsigned char)b[i] < 32 || (unsigned char)b[i] > 126) plain = NO; printf(" %s: %s", what, plain ? "a C string" : "no C string"); if (plain) { printf(" of length %zu", n); for (NSString *x in g) if (!strcmp(x.UTF8String, b)) printf(" [equal to %s]", x.UTF8String); } }
static void text(const char *n, NSString *shortName, NSArray *more) { NSString **p = S(n), *s = nil;
	NSMutableArray *w = [NSMutableArray array]; for (NSUInteger i = 0; i < shortName.length; i++) { NSString *c = [shortName substringWithRange:NSMakeRange(i, 1)]; if ([c isEqual:c.uppercaseString] || !w.count) [w addObject:c]; else [w replaceObjectAtIndex:w.count - 1 withObject:[w.lastObject stringByAppendingString:c]]; }
	NSString *camel = [[shortName substringToIndex:1].lowercaseString stringByAppendingString:[shortName substringFromIndex:1]]; NSMutableArray *g = [NSMutableArray arrayWithObjects:@(n), shortName, camel, join(w, @"-", YES), join(w, @"_", YES), join(w, @" ", YES), join(w, @" ", NO), join(w, @"", YES), join(w, @".", YES), nil]; [g addObjectsFromArray:more];
	NSArray *u = [NSOrderedSet orderedSetWithArray:g].array; if (!strncmp(n, "WFLog", 5)) { void *t = NULL; safe(p, &t, 8); printf("%s:", n); ctext("points to", t, u); puts(""); return; }
	void *t = NULL; if (!p || !safe(p, &t, 8)) { printf("%s: missing\n", n); return; } s = *p; if (![s isKindOfClass:[NSString class]]) { printf("%s: no string\n", n); return; } printf("%s: length %lu", n, (unsigned long)s.length); for (NSString *x in [NSOrderedSet orderedSetWithArray:g]) if ([s isEqual:x]) printf(" [equal to %s]", x.UTF8String); puts(""); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); m = dlopen("/System/Library/PrivateFrameworks/ContentKit.framework/ContentKit", RTLD_NOW); if (!m) { puts("not opened"); return 1; }
	if (k == 0) for (NSString *n in @[ @"WFAlert", @"WFAlertButton", @"WFApplicationContext", @"WFContentCollection", @"WFContentItem", @"WFFileRepresentation", @"WFTemporaryFileManager" ]) { Class x = dlsym(m, [@"OBJC_CLASS_$_" stringByAppendingString:n].UTF8String); printf("class %s", n.UTF8String); if (!x) printf(" missing"); for (Class y = class_getSuperclass(x); y; y = class_getSuperclass(y)) printf(" < %s", class_getName(y)); printf("; NSSecureCoding %d, NSCopying %d\n", [x conformsToProtocol:@protocol(NSSecureCoding)], [x conformsToProtocol:@protocol(NSCopying)]); }
	if (k == 1) { Dl_info i; for (NSString *n in @[ @"WFCategoryAppleIntelligence", @"WFLocalizedDisplayNameForContentCategory" ]) { void *a = S(n.UTF8String); unsigned long z; extern const struct mach_header_64 _mh_execute_header; dladdr(a, &i); uint8_t *t = getsectiondata(i.dli_fbase, "__TEXT", "__text", &z); printf("%s: in the code %d\n", n.UTF8String, (uint8_t *)a >= t && (uint8_t *)a < t + z); } }
	if (k == 2) text("WFCategoryAppleIntelligence", @"AppleIntelligence", @[ @"Apple Intelligence", @"WFCategoryAppleIntelligence", @"CategoryAppleIntelligence" ]);
	if (k == 3) text("WFHandoffContinueWorkflowActivityType", @"ContinueWorkflow", @[ @"com.apple.shortcuts.continue-workflow", @"com.apple.shortcuts.continueworkflow", @"com.apple.shortcuts.ContinueWorkflow", @"is.workflow.my.continue-workflow", @"is.workflow.my.app.continue-workflow", @"com.apple.siri.shortcuts.continue-workflow", @"is.workflow.continue", @"com.apple.shortcuts.handoff" ]);
	if (k == 4) text("WFHandoffSourceKey", @"HandoffSource", @[ @"source", @"Source", @"WFHandoffSource" ]);
	if (k == 5) text("WFHandoffWorkflowControllerStateDataKey", @"WorkflowControllerStateData", @[ @"WFHandoffWorkflowControllerStateData", @"stateData", @"state-data", @"StateData", @"controllerStateData", @"data" ]);
	if (k == 6) text("WFHandoffWorkflowControllerStateKey", @"WorkflowControllerState", @[ @"WFHandoffWorkflowControllerState", @"state", @"State", @"controllerState" ]);
	if (k == 7) text("WFWorkflowActiveURLScheme", @"Workflow", @[ @"shortcuts", @"shortcuts-active", @"workflow-active", @"shortcuts-production", @"active-shortcuts" ]);
	if (k == 8 || k == 9) { id (*f)(id) = S("WFLocalizedDisplayNameForContentCategory"); NSString *a = k == 8 ? @"NoSuchCategory" : *(NSString **)S("WFCategoryAppleIntelligence"), *o = f(a); printf("name of %s: %s, the same as the argument %d, length %lu, equal to our words %d\n", k == 8 ? "an unknown category" : "the category", !o ? "nil" : [o isKindOfClass:[NSString class]] ? "a string" : "an object", [o isEqual:a], (unsigned long)[o length], [o isEqual:@"Apple Intelligence"]); }
	if (k == 10) { id o = ((id (*)(id))S("WFLocalizedDisplayNameForContentCategory"))(nil); printf("name of nil: %s\n", o ? "an object" : "nil"); }
	return 0; } }
