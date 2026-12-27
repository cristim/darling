#import <HealthKit/HealthKit.h>
// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
static NSString *raised(void (^b)(void)) { @try { b(); return @"no"; } @catch (NSException *e) { return [NSString stringWithFormat:@"yes invalid argument %d info %d", [e.name isEqual:NSInvalidArgumentException], (int) e.userInfo.count]; } }
int main(void) { @autoreleasepool {
  NSDate *a = [NSDate dateWithTimeIntervalSinceReferenceDate:1000], *b = [a dateByAddingTimeInterval:600];
  for (NSString *n in @[ @"appleStandHour", @"appleWalkingSteadinessEvent", @"audioExposureEvent", @"cervicalMucusQuality", @"contraceptive", @"environmentalAudioExposureEvent", @"handwashingEvent", @"headphoneAudioExposureEvent", @"highHeartRateEvent", @"hypertensionEvent", @"infrequentMenstrualCycles", @"intermenstrualBleeding", @"irregularHeartRhythmEvent", @"irregularMenstrualCycles", @"lactation", @"lowCardioFitnessEvent", @"lowHeartRateEvent", @"menstrualFlow", @"mindfulSession", @"ovulationTestResult", @"persistentIntermenstrualBleeding", @"pregnancy", @"pregnancyTestResult", @"progesteroneTestResult", @"prolongedMenstrualPeriods", @"sexualActivity", @"sleepAnalysis", @"toothbrushingEvent",  ]) {
    if ([n isEqual:@"environmentalAudioExposureEvent"]) continue;
    NSString *i = [NSString stringWithFormat:@"HKCategoryTypeIdentifier%@%@", [[n substringToIndex:1] uppercaseString], [n substringFromIndex:1]];
    HKCategoryType *t = [HKObjectType categoryTypeForIdentifier:i];
    if (!t) { printf("%s none\n", n.UTF8String); continue; }
    NSMutableString *v = [NSMutableString string]; __block int m = 0;
    for (int x = -1; x < 12; x++) if ([raised(^{ [HKCategorySample categorySampleWithType:t value:x startDate:a endDate:b metadata:@{HKMetadataKeyMenstrualCycleStart: @YES, HKMetadataKeyAppleDeviceCalibrated: @YES}]; m++; }) isEqual:@"no"]) [v appendFormat:@" %d", x];
    NSMutableString *w = [NSMutableString string];
    for (int x = -1; x < 12; x++) if ([raised(^{ [HKCategorySample categorySampleWithType:t value:x startDate:a endDate:b]; }) isEqual:@"no"]) [w appendFormat:@" %d", x];
    __block double mn = -1, mx = -1; NSString *r1 = raised(^{ mn = t.minimumAllowedDuration; }), *r2 = raised(^{ mx = t.maximumAllowedDuration; }); if (![r1 isEqual:@"no"] || ![r2 isEqual:@"no"]) printf("%s min raises %s, max raises %s\n", n.UTF8String, r1.UTF8String, r2.UTF8String);
    printf("%s restricted %d %d min %.0f max %.0f values%s | with metadata%s\n", n.UTF8String, t.isMinimumDurationRestricted, t.isMaximumDurationRestricted, mn, mx, w.UTF8String, v.UTF8String);
  }
  HKCategoryType *t = [HKObjectType categoryTypeForIdentifier:HKCategoryTypeIdentifierMindfulSession];
  #define T(n, x) printf("%s: %s\n", n, raised(^{ (void) (x); }).UTF8String)
  T("reversed", [HKCategorySample categorySampleWithType:t value:0 startDate:b endDate:a]);
  T("too long", [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:[a dateByAddingTimeInterval:2419201]]);
  T("wrong value", [HKCategorySample categorySampleWithType:t value:7 startDate:a endDate:b]);
  T("array metadata", [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:b metadata:(@{@"a": @[ @1 ]})]);
  T("date metadata", [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:b metadata:(@{@"a": a})]);
  T("same dates", [HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:a]);
  T("valence 1.5", [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:1.5 labels:@[] associations:@[]]);
  T("kind 9", [HKStateOfMind stateOfMindWithDate:a kind:(HKStateOfMindKind) 9 valence:0 labels:@[] associations:@[]]);
  T("label 99", [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:0 labels:@[ @99 ] associations:@[]]);
  T("association 99", [HKStateOfMind stateOfMindWithDate:a kind:HKStateOfMindKindDailyMood valence:0 labels:@[] associations:@[ @99 ]]);
  T("authorize nothing", [[HKHealthStore new] requestAuthorizationToShareTypes:nil readTypes:nil completion:^(BOOL s, NSError *e) {}]);
  T("authorize", [[HKHealthStore new] requestAuthorizationToShareTypes:[NSSet setWithObject:t] readTypes:nil completion:^(BOOL s, NSError *e) {}]);
  T("save nothing", [[HKHealthStore new] saveObjects:@[] withCompletion:^(BOOL s, NSError *e) {}]);
  dispatch_semaphore_t q = dispatch_semaphore_create(0); __block int main = -1;
  [[HKHealthStore new] saveObject:[HKCategorySample categorySampleWithType:t value:0 startDate:a endDate:b] withCompletion:^(BOOL s, NSError *e) { main = [NSThread isMainThread]; printf("save ok %d code %d description key %d\n", s, (int) e.code, e.userInfo[NSLocalizedDescriptionKey] != nil); dispatch_semaphore_signal(q); }];
  dispatch_semaphore_wait(q, dispatch_time(DISPATCH_TIME_NOW, 5e9)); printf("save on main thread %d\n", main);
} return 0; }
