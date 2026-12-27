#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/stat.h>
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); int w = atoi(argv[1]); @autoreleasepool {
	CFURLRef (*f)(CFURLRef) = dlsym(RTLD_DEFAULT, "_CFURLPromiseCopyPhysicalURL"); CFStringRef *kp = dlsym(RTLD_DEFAULT, "_kCFURLPromisePhysicalURLKey"); printf("C5 function %d key %s\n", f != NULL, kp ? [(__bridge NSString *)*kp UTF8String] : "missing"); if (!f || !kp) return 1;
	NSString *a = [NSTemporaryDirectory() stringByAppendingPathComponent:@"c5-a.txt"], *b = [NSTemporaryDirectory() stringByAppendingPathComponent:@"c5-b.txt"]; [@"a" writeToFile:a atomically:NO encoding:4 error:nil]; [@"b" writeToFile:b atomically:NO encoding:4 error:nil];
	NSURL *u = w == 1 ? [NSURL fileURLWithPath:@"/nonexistent/c5"] : w == 2 ? [NSURL URLWithString:@"http://a.b/c"] : [NSURL fileURLWithPath:a]; NSURL *phys = [NSURL fileURLWithPath:b];
	CFURLRef r = f((__bridge CFURLRef)u); printf("C5 %d before %s\n", w, r ? "a URL" : "NULL");
	id value = w == 3 ? (id)@"a string" : phys;
	if (w == 4) { CFErrorRef e = NULL; Boolean ok = CFURLSetResourcePropertyForKey((__bridge CFURLRef)u, *kp, (__bridge CFTypeRef)value, &e); printf("C5 4 set (not temporary) %d error %ld\n", ok, e ? CFErrorGetCode(e) : 0); }
	else CFURLSetTemporaryResourcePropertyForKey((__bridge CFURLRef)u, *kp, (__bridge CFTypeRef)value);
	CFTypeRef got = NULL; CFErrorRef e2 = NULL; Boolean ok = CFURLCopyResourcePropertyForKey((__bridge CFURLRef)u, *kp, &got, &e2); printf("C5 %d property read %d value %s same %d error %ld\n", w, ok, got ? "there" : "NULL", got == (__bridge CFTypeRef)value, e2 ? CFErrorGetCode(e2) : 0);
	r = f((__bridge CFURLRef)u); printf("C5 %d after %s equal %d same object %d retain count %ld\n", w, r ? "a value" : "NULL", r && CFEqual(r, (__bridge CFTypeRef)value), r == (__bridge CFURLRef)value, r ? CFGetRetainCount(r) : 0);
	} return 0; }
