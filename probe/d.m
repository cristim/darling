// d.m NAME SECOND THIRD RESET: lengths of day texts for all kinds of masks. No text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool {
	void *m = dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_NOW); id (*f)(unsigned long, long, long) = dlsym(m, v[1]);
	if (atoi(v[4])) ((void (*)(void))dlsym(m, "ResetTimeFormatter"))();
	printf("%s second %s third %s reset %s:", v[1], v[2], v[3], v[4]); NSMutableSet *s = [NSMutableSet set]; id first = nil;
	for (int i = 0; i < 9; i++) { unsigned masks[] = { 0, 1, 2, 4, 8, 16, 32, 64, 127 }; id o = f(masks[i], atol(v[2]), atol(v[3])); if (!o) { printf(" nil"); continue; } printf(" %lu%s", (unsigned long)[o length], [o isKindOfClass:[NSString class]] ? "" : "(no string)"); if (i && i < 8) [s addObject:o]; if (i == 0) first = o; }
	printf(" | different %lu, contains the text for 0: %d\n", (unsigned long)[s count], first && [s containsObject:first]); return 0; } }
