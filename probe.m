// Runtime API only: the bundle NewsCore's exported FCBundle() returns, and the files in its resources.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	void *h = dlopen("/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore", RTLD_NOW); printf("P NewsCore loaded %d\n", h != NULL);
	NSBundle *(*f)(void) = (void *)dlsym(h, "FCBundle"); printf("P FCBundle exported %d\n", f != NULL); if (!f) return 1;
	NSBundle *b = f(); printf("P FCBundle %s\nP identifier %s resourcePath %s\n", b.bundlePath.UTF8String, b.bundleIdentifier.UTF8String, b.resourcePath.UTF8String);
	NSArray *all = [NSFileManager.defaultManager contentsOfDirectoryAtPath:b.resourcePath error:NULL]; printf("P %lu entries\n", all.count);
	for (NSString *n in all) if (![n hasSuffix:@".lproj"]) printf("P   %s\n", n.UTF8String); }
	return 0; }
