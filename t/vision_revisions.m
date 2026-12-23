#import <Foundation/Foundation.h>
#import <Vision/Vision.h>
#include <stdio.h>
static void show(const char *name, Class c)
{
	NSMutableString *all = [NSMutableString string];
	NSIndexSet *set = [c supportedRevisions];
	for (NSUInteger i = [set firstIndex]; i != NSNotFound; i = [set indexGreaterThanIndex:i])
		[all appendFormat:@" %lu", (unsigned long)i];
	printf("V2: %s current, default, supported = %lu, %lu,%s\n", name, (unsigned long)[c currentRevision],
	       (unsigned long)[c defaultRevision], [all UTF8String]);
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	show("VNCalculateImageAestheticsScoresRequest", [VNCalculateImageAestheticsScoresRequest class]);
	show("VNGenerateForegroundInstanceMaskRequest", [VNGenerateForegroundInstanceMaskRequest class]);
	show("VNGeneratePersonInstanceMaskRequest", [VNGeneratePersonInstanceMaskRequest class]);
	[pool drain];
	return 0;
}
