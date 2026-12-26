// Who hears a notification? Observers of one sender, another sender and any sender; posts without, with the same and with another sender.
#import <Foundation/Foundation.h>
static int calls;
@interface O : NSObject @end
@implementation O - (void)note:(NSNotification *)n { calls++; } @end
static void hear(CFNotificationCenterRef c, void *o, CFNotificationName n, const void *s, CFDictionaryRef i) { calls++; }
int main(void)
{
	@autoreleasepool {
		id a = @"sender a", b = @"sender b"; NSNotificationCenter *ns = NSNotificationCenter.defaultCenter; CFNotificationCenterRef cf = CFNotificationCenterGetLocalCenter();
		id senders[] = { nil, a, b }; const char *names[] = { "nil", "a", "b" };
		for (int named = 0; named < 2; named++) for (int w = 0; w < 3; w++) for (int p = 0; p < 3; p++) {
			O *o = [O new]; calls = 0; [ns addObserver:o selector:@selector(note:) name:named ? @"DarlingProbe" : nil object:senders[w]];
			[ns postNotificationName:@"DarlingProbe" object:senders[p]]; int n = calls; [ns removeObserver:o];
			calls = 0; id token = [ns addObserverForName:named ? @"DarlingProbe" : nil object:senders[w] queue:nil usingBlock:^(NSNotification *x) { calls++; }];
			[ns postNotificationName:@"DarlingProbe" object:senders[p]]; int k = calls; [ns removeObserver:token];
			calls = 0; if (named || w) { CFNotificationCenterAddObserver(cf, &calls, hear, named ? CFSTR("DarlingProbe") : NULL, (__bridge void *)senders[w], CFNotificationSuspensionBehaviorDeliverImmediately);
			CFNotificationCenterPostNotification(cf, CFSTR("DarlingProbe"), (__bridge void *)senders[p], NULL, true); }
			int c = calls; CFNotificationCenterRemoveEveryObserver(cf, &calls);
			printf("name %s, observes %s, posted by %s: selector %d block %d CF %d\n", named ? "given" : "nil", names[w], names[p], n, k, c);
		}
	}
	return 0;
}
