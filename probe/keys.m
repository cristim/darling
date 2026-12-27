// Compares guesses with exported NSString constants. Prints only the length and which guess is equal, never another text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool {
	void *l = dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_NOW);
	for (NSString *n in [@"MTTimerManagerFiringTimerChanged MTTimerManagerPreferencesChanged MTTimerManagerStateReset MTTimerManagerTimersChanged MobileTimerFrameworkPreferencesChanged kMTCAClockAlarmActivations kMTCAClockAlarmDeactivations kMTCAStopwatchLaps kMTCAStopwatchPauses kMTCAStopwatchResets kMTCAStopwatchStarts kMTCATimerCancels kMTCATimerPauses kMTCATimerResumes kMTCATimerStarts kMTCAWorldClockAdds kMTCAWorldClockRemoves kStartTimerActionID kStopTimerActionID" componentsSeparatedByString:@" "]) {
		NSString **p = (NSString **)dlsym(l, [n UTF8String]); if (!p) { printf("%s missing\n", [n UTF8String]); continue; }
		if (![*p isKindOfClass:[NSString class]]) { printf("%s no string\n", [n UTF8String]); continue; }
		NSString *s = [n hasPrefix:@"kMTCA"] ? [n substringFromIndex:5] : [n hasPrefix:@"k"] ? [n substringFromIndex:1] : n;
		NSArray *g = @[n, [n substringFromIndex:1], s, [@"MTCA" stringByAppendingString:s], [n stringByAppendingString:@"Notification"], [s stringByReplacingOccurrencesOfString:@"ID" withString:@""]];
		printf("%s length %lu", [n UTF8String], (unsigned long)[*p length]); BOOL hit = NO;
		for (NSString *x in g) if (!hit && [*p isEqualToString:x]) { printf(" equal to the guess %s", [x UTF8String]); hit = YES; }
		puts(hit ? "" : " no guess equal"); }
	return 0; } }
