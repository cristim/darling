// Starts itself once per scenario, so that no scenario sees another one's lookups.
#import <Foundation/Foundation.h>
#include <stdio.h>

@interface RShape : NSObject
@property (copy) NSString *name;
@end
@implementation RShape
@synthesize name;
@end

static NSScriptClassDescription *makeClass(void)
{
	NSDictionary *name = [NSDictionary dictionaryWithObjectsAndKeys:@"NSString", @"Type", @"pnam", @"AppleEventCode", nil];
	return [[NSScriptClassDescription alloc] initWithSuiteName:@"RSuite" className:@"RShape"
		dictionary:[NSDictionary dictionaryWithObjectsAndKeys:@"rshp", @"AppleEventCode",
			[NSDictionary dictionaryWithObject:name forKey:@"name"], @"Attributes", nil]];
}

static NSScriptCommandDescription *makeCommand(void)
{
	return [[NSScriptCommandDescription alloc] initWithSuiteName:@"RSuite" commandName:@"Go"
		dictionary:[NSDictionary dictionaryWithObjectsAndKeys:@"NSScriptCommand", @"CommandClass", @"goto", @"AppleEventCode",
			@"rcmd", @"AppleEventClassCode", nil]];
}

static void state(const char *q, NSScriptClassDescription *c, NSScriptCommandDescription *k)
{
	NSScriptSuiteRegistry *r = [NSScriptSuiteRegistry sharedScriptSuiteRegistry];
	printf("R2: %s: suite listed = %d\n", q, [[r suiteNames] containsObject:@"RSuite"]);
	printf("R2: %s: classes, commands in suite = %lu, %lu\n", q, (unsigned long)[[r classDescriptionsInSuite:@"RSuite"] count],
		(unsigned long)[[r commandDescriptionsInSuite:@"RSuite"] count]);
	printf("R2: %s: class by code is ours = %d\n", q, c != nil && [r classDescriptionWithAppleEventCode:'rshp'] == c);
	printf("R2: %s: command by code is ours = %d\n", q,
		k != nil && [r commandDescriptionWithAppleEventClass:'rcmd' andAppleEventCode:'goto'] == k);
	id script = [NSScriptClassDescription classDescriptionForClass:[RShape class]];
	id plain = [NSClassDescription classDescriptionForClass:[RShape class]];
	printf("R2: %s: script lookup for class nil, ours = %d, %d\n", q, script == nil, script != nil && script == c);
	printf("R2: %s: plain lookup for class nil, ours = %d, %d\n", q, plain == nil, plain != nil && plain == c);
	printf("R2: %s: classCode = 0x%x\n", q, (unsigned)[[[[RShape alloc] init] autorelease] classCode]);
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	static const char *const names[] = {"init is the first use", "registry made first, then init", "init, then register",
		"register class only by the plain method"};
	if (argc < 2) {
		for (int i = 0; i < 4; i++) {
			NSTask *task = [[[NSTask alloc] init] autorelease];
			[task setLaunchPath:[[[NSProcessInfo processInfo] arguments] objectAtIndex:0]];
			[task setArguments:[NSArray arrayWithObject:[NSString stringWithFormat:@"%d", i]]];
			[task launch];
			[task waitUntilExit];
			printf("R2: %s: exit status = %d\n", names[i], [task terminationStatus]);
		}
		return 0;
	}
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	int which = argv[1][0] - '0';
	const char *q = names[which & 3];
	if (which == 1)
		[NSScriptSuiteRegistry sharedScriptSuiteRegistry];
	NSScriptClassDescription *c = makeClass();
	NSScriptCommandDescription *k = makeCommand();
	printf("R2: %s: made class, command = %d, %d\n", q, c != nil, k != nil);
	if (which == 2) {
		[[NSScriptSuiteRegistry sharedScriptSuiteRegistry] registerClassDescription:c];
		[[NSScriptSuiteRegistry sharedScriptSuiteRegistry] registerCommandDescription:k];
	}
	if (which == 3)
		[NSClassDescription registerClassDescription:c forClass:[RShape class]];
	state(q, c, k);
	[pool drain];
	return 0;
}
