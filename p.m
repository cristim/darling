#import <HealthKit/HealthKit.h>
// With the privacy texts in its Info.plist. Prints numbers, booleans and whether something equals our own guess.
static void ask(const char *n, NSSet *share, NSSet *read) { dispatch_semaphore_t q = dispatch_semaphore_create(0); @try { [[HKHealthStore new] requestAuthorizationToShareTypes:share readTypes:read completion:^(BOOL ok, NSError *e) { printf("%s: ok %d code %d healthkit %d main %d\n", n, ok, (int) e.code, [e.domain isEqual:HKErrorDomain], [NSThread isMainThread]); dispatch_semaphore_signal(q); }]; if (dispatch_semaphore_wait(q, dispatch_time(DISPATCH_TIME_NOW, 10e9))) printf("%s: no answer\n", n); } @catch (NSException *e) { printf("%s: raises, invalid argument %d\n", n, [e.name isEqual:NSInvalidArgumentException]); } }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
  printf("has texts %d\n", [NSBundle.mainBundle objectForInfoDictionaryKey:@"NSHealthShareUsageDescription"] != nil);
  NSSet *t = [NSSet setWithObject:[HKObjectType categoryTypeForIdentifier:HKCategoryTypeIdentifierMindfulSession]];
  ask("both", t, t); ask("share only", t, nil); ask("read only", nil, t); ask("nil", nil, nil); ask("empty", [NSSet set], [NSSet set]);
} return 0; }
