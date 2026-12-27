// Compares key constants with guesses (their names, short forms, public IPP keywords of RFC 8011 and PWG 5100). Prints lengths and equal or not, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool {
	void *m = dlopen("/System/Library/PrivateFrameworks/PrintKit.framework/PrintKit", RTLD_NOW);
	NSDictionary *g = @{ @"PKCopiesKey": @[@"copies", @"Copies"], @"PKDuplexKey": @[@"sides", @"duplex", @"Duplex"], @"PKFileTypeKey": @[@"document-format", @"file-type", @"FileType", @"fileType"],
		@"PKOutputModeKey": @[@"print-color-mode", @"output-mode", @"OutputMode", @"ColorModel"], @"PKOutputModeAutoGray": @[@"auto-monochrome", @"auto-gray", @"AutoGray"], @"PKOutputModeGray": @[@"monochrome", @"gray", @"Gray"],
		@"PKOutputModeProcessGray": @[@"process-monochrome", @"process-gray", @"ProcessGray"], @"PKPageCountKey": @[@"page-count", @"job-pages", @"job-impressions", @"PageCount", @"job-media-sheets"], @"PKPageNumberKey": @[@"page-number", @"PageNumber", @"job-impressions-completed", @"job-media-sheets-completed"],
		@"PKPrinterReasonsChangedNotification": @[@"PKPrinterReasonsChanged", @"com.apple.PrintKit.PKPrinterReasonsChanged"], @"PKiCloudPrintersChangedNotification": @[@"PKiCloudPrintersChanged", @"com.apple.PrintKit.PKiCloudPrintersChanged"] };
	for (NSString *n in [[g allKeys] sortedArrayUsingSelector:@selector(compare:)]) {
		id *p = dlsym(m, [n UTF8String]); if (!p) { printf("%s missing\n", [n UTF8String]); continue; } id o = *p;
		if (![o isKindOfClass:[NSString class]]) { printf("%s is no string\n", [n UTF8String]); continue; }
		const char *hit = "no guess equal"; char b[128];
		for (NSString *x in [g[n] arrayByAddingObject:n]) if ([o isEqualToString:x]) { snprintf(b, 128, "equal to the guess %s", [x UTF8String]); hit = b; }
		printf("%s length %lu %s\n", [n UTF8String], (unsigned long)[o length], hit); }
	return 0; } }
