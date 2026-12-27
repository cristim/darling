// Compares guesses with exported NSString constants. Prints only the length and which guess is equal, never the text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#define P "/System/Library/PrivateFrameworks/"
static void key(void *l, const char *n, NSArray *guesses) {
	NSString **p = (NSString **)dlsym(l, n); if (!p) { printf("%s missing\n", n); return; }
	if (![*p isKindOfClass:[NSString class]]) { printf("%s no string\n", n); return; }
	printf("%s length %lu", n, (unsigned long)[*p length]); BOOL hit = NO;
	for (NSString *g in [@[@(n), [@(n) substringFromIndex:1]] arrayByAddingObjectsFromArray:guesses]) if ([*p isEqualToString:g]) { printf(" equal to the guess %s", [g UTF8String]); hit = YES; }
	puts(hit ? "" : " no guess equal"); }
int main(void) { @autoreleasepool {
	void *s = dlopen(P "SetupAssistantFramework.framework/SetupAssistantFramework", RTLD_NOW), *m = dlopen(P "MobileObliteration.framework/MobileObliteration", RTLD_NOW);
	key(s, "kSetupAssistantWindowDataKey", @[@"SetupAssistantWindowData", @"WindowData", @"windowData", @"Data", @"data"]);
	key(s, "kSetupAssistantWindowScreenNumberKey", @[@"SetupAssistantWindowScreenNumber", @"WindowScreenNumber", @"ScreenNumber", @"screenNumber", @"NSScreenNumber"]);
	key(s, "kSetupAssistantWindowXPositionKey", @[@"SetupAssistantWindowXPosition", @"WindowXPosition", @"XPosition", @"xPosition", @"X", @"x"]);
	key(s, "kSetupAssistantWindowYPositionKey", @[@"SetupAssistantWindowYPosition", @"WindowYPosition", @"YPosition", @"yPosition", @"Y", @"y"]);
	key(m, "kObliterationMessageKey", @[@"ObliterationMessage", @"Message", @"message", @"DisplayMessage"]);
	key(m, "kObliterationTypeKey", @[@"ObliterationType", @"Type", @"type"]);
	key(m, "kObliterationTypeWipeAndBrick", @[@"ObliterationTypeWipeAndBrick", @"WipeAndBrick", @"wipeAndBrick", @"ObliterateDataPartition"]);
	return 0; } }
