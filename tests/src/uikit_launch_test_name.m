// CFLAGS: -fobjc-arc -Isrc/frameworks/UIKit/include -F/System/iOSSupport/System/Library/Frameworks -framework Foundation -framework UIKit
/* Proof only: -[UIApplication _launchTestName] on its own. */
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
	CHECK([[application _launchTestName] isEqual:@"launch"]);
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
