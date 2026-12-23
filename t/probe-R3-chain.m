// Which of three classes in one inheritance chain, all with the same event code, does the registry answer?
#import <Foundation/Foundation.h>
#include <stdio.h>

@interface RQTop : NSObject
@end
@implementation RQTop
@end
@interface RQMiddle : RQTop
@end
@implementation RQMiddle
@end
@interface RQLeaf : RQMiddle
@end
@implementation RQLeaf
@end

static NSScriptClassDescription *make(NSString *suite, NSString *name, NSString *super)
{
	NSMutableDictionary *d = [NSMutableDictionary dictionaryWithObject:@"rqcd" forKey:@"AppleEventCode"];
	if (super != nil)
		[d setObject:super forKey:@"Superclass"];
	return [[NSScriptClassDescription alloc] initWithSuiteName:suite className:name dictionary:d];
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	static const char *const orders[] = {"012", "021", "102", "120", "201", "210"};
	for (int real = 0; real < 2; real++)
		for (int qualified = 0; qualified < 2; qualified++)
			for (int o = 0; o < 6; o++) {
				NSString *names[3] = {real ? @"RQTop" : @"RQNoTop", real ? @"RQMiddle" : @"RQNoMiddle", real ? @"RQLeaf" : @"RQNoLeaf"};
				NSString *suite = @"RQSuite";
				NSScriptSuiteRegistry *registry = [[[NSScriptSuiteRegistry alloc] init] autorelease];
				[NSScriptSuiteRegistry setSharedScriptSuiteRegistry:registry];
				NSScriptClassDescription *made[3];
				for (int i = 0; i < 3; i++) {
					NSString *super = i == 0 ? nil : qualified ? [NSString stringWithFormat:@"%@.%@", suite, names[i - 1]] : names[i - 1];
					made[i] = make(suite, names[i], super);
				}
				for (int i = 0; i < 3; i++)
					[registry registerClassDescription:made[orders[o][i] - '0']];
				@try {
					NSScriptClassDescription *got = [registry classDescriptionWithAppleEventCode:'rqcd'];
					printf("R3: real classes %d, qualified superclass %d, order %s: answer = %s, leaf's superclass = %s\n", real, qualified,
						orders[o], got == nil ? "nil" : [[got className] UTF8String],
						[made[2] superclassDescription] == nil ? "nil" : [[[made[2] superclassDescription] className] UTF8String]);
				} @catch (NSException *x) {
					printf("R3: real classes %d, qualified superclass %d, order %s: exception = %s\n", real, qualified, orders[o],
						[[x reason] UTF8String]);
				}
			}
	[pool drain];
	return 0;
}
