// CFLAGS: -framework Foundation -framework AppKit
// What does a new NSPDFInfo hold, and what does its copy and archive keep?
#import <AppKit/AppKit.h>
#include <stdio.h>

static void show(const char *what, NSPDFInfo *i)
{
	NSURL *url = i.URL; NSArray *tags = i.tagNames; NSMutableDictionary *a = i.attributes;
	printf("D: %s: URL %s\n", what, url ? [[url absoluteString] UTF8String] : "nil");
	printf("D: %s: extension hidden %d\n", what, i.fileExtensionHidden);
	printf("D: %s: tags nil %d, count %lu\n", what, tags == nil, (unsigned long)[tags count]);
	printf("D: %s: attributes nil %d, count %lu, mutable %d\n", what, a == nil, (unsigned long)[a count], [a isKindOfClass: [NSMutableDictionary class]]);
	for (id k in a) printf("D: %s: attribute %s = %s\n", what, [[k description] UTF8String], [[[a objectForKey: k] description] UTF8String]);
	printf("D: %s: orientation %ld, paper %g x %g\n", what, (long)i.orientation, i.paperSize.width, i.paperSize.height);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	NSPDFInfo *i = [[NSPDFInfo alloc] init];
	show("new", i);
	i.fileExtensionHidden = YES; printf("D: hidden after YES = %d\n", i.fileExtensionHidden);
	i.fileExtensionHidden = NO; printf("D: hidden after NO = %d\n", i.fileExtensionHidden);
	i.tagNames = [NSArray arrayWithObject: @"red"]; i.tagNames = [NSArray array]; printf("D: tags after empty = nil %d\n", i.tagNames == nil);
	show("copy", [i copy]);
	show("new print info", ({ NSPDFInfo *j = [[NSPDFInfo alloc] init]; [j.attributes setObject: @"v" forKey: @"k"]; j; }));
	[pool drain];
	return 0;
}
