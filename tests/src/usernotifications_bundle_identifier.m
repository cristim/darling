// CFLAGS: -fobjc-arc -framework Foundation -framework UserNotifications
/* A notification centre for an app that is named by its bundle identifier, as News makes one, as it behaves on
 * macOS 26.7.3. */
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>

@interface UNUserNotificationCenter (SPI)
- (instancetype)initWithBundleIdentifier:(NSString *)bundleIdentifier;
@property (copy) NSString *bundleIdentifier;
@end

static int failures;
#define CHECK(...) do { int ok = !!(__VA_ARGS__); printf("%s %s\n", ok ? "PASS" : "FAIL", #__VA_ARGS__); failures += !ok; } while (0)

int main(void)
{
	@autoreleasepool {
		NSMutableString *name = [@"org.example.one" mutableCopy];
		UNUserNotificationCenter *one = [[UNUserNotificationCenter alloc] initWithBundleIdentifier:name];
		[name setString:@"changed"];
		CHECK([one isMemberOfClass:[UNUserNotificationCenter class]] && [one.bundleIdentifier isEqual:@"org.example.one"]);
		CHECK([[UNUserNotificationCenter alloc] initWithBundleIdentifier:@"org.example.one"] != one);
		one.bundleIdentifier = @"org.example.two";
		CHECK([one.bundleIdentifier isEqual:@"org.example.two"]);

		NSString *reason = nil;
		@try {
			(void)[[UNUserNotificationCenter alloc] initWithBundleIdentifier:nil];
		} @catch (NSException *exception) {
			reason = [exception.name stringByAppendingFormat:@": %@", exception.reason];
		}
		CHECK([reason isEqual:@"NSInternalInconsistencyException: Invalid parameter not satisfying: bundleIdentifier != nil"]);
		printf("%d failures\n", failures);
		return failures != 0;
	}
}
