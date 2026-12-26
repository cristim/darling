#import <UIKit/UIKit.h>
#include <stdio.h>
@interface UIApplication (Probe) - (void)startedTest:(id)n; - (void)finishedTest:(id)n; - (void)finishedTest:(id)n extraResults:(id)r; - (void)failedTest:(id)n; - (void)failedTest:(id)n withFailure:(id)f; - (BOOL)isRunningTest; - (BOOL)isRunningTest:(id)n; - (id)_currentTests; - (id)resultsForTest:(id)n; - (id)_extendLaunchTest; - (BOOL)launchedToTest; - (void)startedSubTest:(id)s forTest:(id)t; - (void)finishedSubTest:(id)s forTest:(id)t; @end
static void show(UIApplication *a, const char *w) { printf("P %-34s running %d launch %d other %d tests %s results %s extend %s\n", w, [a isRunningTest], [a isRunningTest:@"launch"], [a isRunningTest:@"other"], [[a _currentTests] description].UTF8String, [[a resultsForTest:@"launch"] description].UTF8String, [[a _extendLaunchTest] description].UTF8String); }
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
	show(a, "at launch"); [a startedTest:@"launch"]; show(a, "started launch"); [a startedSubTest:@"sub" forTest:@"launch"]; show(a, "started sub"); [a finishedSubTest:@"sub" forTest:@"launch"]; show(a, "finished sub"); [a finishedTest:@"launch" extraResults:@{ @"k" : @1 }]; show(a, "finished launch"); [a startedTest:@"other"]; show(a, "started other"); [a failedTest:@"other" withFailure:@"why"]; show(a, "failed other"); [a startedTest:@"other"]; [a finishedTest:@"other"]; show(a, "finished other"); [a startedTest:nil]; show(a, "started nil");
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3e9), dispatch_get_main_queue(), ^{ show(a, "3 s later"); exit(0); }); return YES; }
@end
int main(int argc, char **argv) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool { return UIApplicationMain(argc, argv, nil, @"D"); } }
