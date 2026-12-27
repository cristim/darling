#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool {
	NSArray *a = @[@"", @"/", @"//", @".", @"..", @"a", @"a.", @".a", @"a.b", @"a.b/", @"a.b//", @"/a/b.c", @"/a/b.c/", @"/a/b.c///", @"/a.b/c", @"/a.b/c/", @"/a/.b", @"/a/.b/", @"a.b.c/", @"a..b/", @"a.b./", @"a. b", @"a.b c", @"a.b c/", @"/.a.b", @"/.a/", @"../", @"./", @"a.é/", @"a.b/.", @"~/a.b/", @"a.b\\c", @"a.tar.gz/", @"..a", @"..a/", @"/..a", @"a.-", @"a.b:c", @"a.b:c/", @".a.b/", @"a/..b", @"...", @".../", @"a...", @" .b", @"/ .b/"];
	for (NSString *s in a) { NSMutableString *m = [NSMutableString stringWithString:s]; printf("%s|%s|%s|%s|%s\n", s.UTF8String, s.pathExtension.UTF8String, s.stringByDeletingPathExtension.UTF8String, m.pathExtension.UTF8String, s.lastPathComponent.UTF8String); }
	return 0; } }
