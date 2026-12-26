// CFLAGS: -fobjc-arc -framework Foundation -framework UIKit
/* An app that wasn't started for a performance test has no launch test, as on macOS 26.7.3: neither before nor after it
 * has launched. News asks when it connects its first scene. */
#import <UIKit/UIKit.h>
#include <stdio.h>
#include <stdlib.h>

@interface UIApplication (LaunchTest)
- (NSString *)_launchTestName;
@end

static int failures;
#define CHECK(...) do { int ok = !!(__VA_ARGS__); printf("%s %s\n", ok ? "PASS" : "FAIL", #__VA_ARGS__); failures += !ok; } while (0)

@interface Delegate : UIResponder <UIApplicationDelegate>
@end

@implementation Delegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options
{
	CHECK([application _launchTestName] == nil);
	printf("%d failures\n", failures);
	exit(failures != 0);
}

@end

int main(int argc, char **argv)
{
	@autoreleasepool {
		return UIApplicationMain(argc, argv, nil, NSStringFromClass([Delegate class]));
	}
}
