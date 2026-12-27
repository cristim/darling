#import <HealthKit/HealthKit.h>
// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
static void kind(const char *n, void (^b)(void)) { @try { b(); printf("%s: no exception\n", n); } @catch (NSException *e) { printf("%s: name equals guess %d\n", n, [e.name isEqual:@"_HKObjectValidationFailureException"]); } }
int main(void) { @autoreleasepool {
  NSDate *a = [NSDate dateWithTimeIntervalSinceReferenceDate:1000], *b = [a dateByAddingTimeInterval:600];
  HKCategoryType *t = [HKObjectType categoryTypeForIdentifier:HKCategoryTypeIdentifierMindfulSession], *c = [HKObjectType categoryTypeForIdentifier:HKCategoryTypeIdentifierContraceptive], *f = [HKObjectType categoryTypeForIdentifier:HKCategoryTypeIdentifierMenstrualFlow];
  printf("cycle key equals guess %d\n", [HKMetadataKeyMenstrualCycleStart isEqual:@"HKMenstrualCycleStart"]);
  kind("reversed", ^{ [HKCategorySample categorySampleWithType:t value:0 startDate:b endDate:a]; });
  kind("too long", ^{ [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:[a dateByAddingTimeInterval:2419201]]; });
  kind("wrong value", ^{ [HKCategorySample categorySampleWithType:t value:7 startDate:a endDate:b]; });
  kind("array metadata", ^{ [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:b metadata:(@{@"a": @[ @1 ]})]; });
  kind("flow without key", ^{ [HKCategorySample categorySampleWithType:f value:1 startDate:a endDate:b]; });
  kind("flow with only the key", ^{ [HKCategorySample categorySampleWithType:f value:1 startDate:a endDate:b metadata:@{HKMetadataKeyMenstrualCycleStart: @NO}]; });
  kind("key not a number", ^{ [HKCategorySample categorySampleWithType:f value:1 startDate:a endDate:b metadata:@{HKMetadataKeyMenstrualCycleStart: @"x"}]; });
  kind("valence", ^{ [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:1.5 labels:@[] associations:@[]]; });
  kind("kind", ^{ [HKStateOfMind stateOfMindWithDate:a kind:(HKStateOfMindKind) 9 valence:0 labels:@[] associations:@[]]; });
  kind("label", ^{ [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:0 labels:@[ @99 ] associations:@[]]; });
  kind("association", ^{ [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:0 labels:@[] associations:@[ @99 ]]; });
  kind("endless", ^{ HKCategorySample *s = [HKCategorySample categorySampleWithType:c value:1 startDate:a endDate:NSDate.distantFuture]; printf("undetermined %d\n", s.hasUndeterminedDuration); });
  HKStateOfMind *m = [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:0 labels:@[] associations:@[] metadata:@{}];
  printf("empty metadata of a state of mind is nil %d\n", m.metadata == nil);
  dispatch_semaphore_t q = dispatch_semaphore_create(0);
  @try { [[HKHealthStore new] getRequestStatusForAuthorizationToShareTypes:[NSSet setWithObject:t] readTypes:[NSSet set] completion:^(HKAuthorizationRequestStatus s, NSError *e) { printf("request status %d code %d main %d\n", (int) s, (int) e.code, [NSThread isMainThread]); dispatch_semaphore_signal(q); }];
    printf("request status answered %d\n", dispatch_semaphore_wait(q, dispatch_time(DISPATCH_TIME_NOW, 5e9)) == 0);
  } @catch (NSException *e) { printf("request status raises, invalid argument %d\n", [e.name isEqual:NSInvalidArgumentException]); }
  @try { [[HKHealthStore new] saveObjects:@[] withCompletion:^(BOOL s, NSError *e) { printf("save nothing ok %d code %d\n", s, (int) e.code); dispatch_semaphore_signal(q); }];
    dispatch_semaphore_wait(q, dispatch_time(DISPATCH_TIME_NOW, 5e9));
  } @catch (NSException *e) { printf("save nothing raises\n"); }
} return 0; }
