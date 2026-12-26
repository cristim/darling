// phone CASE ARGUMENT...: CorePhoneNumbers functions called with public types, one call per process.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
static NSString *arg(const char *a) { return strcmp(a, "nil") ? @(a) : nil; }
static NSString *text(CFTypeRef s) { return s ? [NSString stringWithFormat:@"\"%@\"", (__bridge id)s] : @"nil"; }
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IOLBF, 0);
	@autoreleasepool {
		void *h = dlopen("/System/Library/PrivateFrameworks/CorePhoneNumbers.framework/CorePhoneNumbers", RTLD_NOW);
		CFTypeRef (*create)(CFAllocatorRef, CFStringRef, CFStringRef) = dlsym(h, "CFPhoneNumberCreate");
		CFTypeRef (*string)(CFAllocatorRef, CFTypeRef, long) = dlsym(h, "CFPhoneNumberCreateString");
		CFTypeRef (*guess)(CFStringRef) = dlsym(h, "PNCopyBestGuessCountryCodeForNumber");
		if (!create || !string || !guess) { puts("missing"); return 2; }
		if (!strcmp(argv[1], "styles")) {
			CFTypeRef n = create(NULL, (__bridge CFStringRef)arg(argv[2]), (__bridge CFStringRef)arg(argv[3]));
			printf("number %s\n", n ? "present" : "nil");
			if (n) for (long s = 0; s < 4; s++) printf(" %ld %s", s, text(string(NULL, n, s)).UTF8String);
			puts("");
		} else if (!strcmp(argv[1], "equal")) {
			CFTypeRef a = create(NULL, (__bridge CFStringRef)@(argv[2]), (__bridge CFStringRef)@(argv[3])), b = create(NULL, (__bridge CFStringRef)@(argv[4]), (__bridge CFStringRef)@(argv[5]));
			printf("equal %d same hash %d same object %d\n", CFEqual(a, b), CFHash(a) == CFHash(b), a == b);
		} else if (!strcmp(argv[1], "nil-number")) {
			printf("%s\n", text(string(NULL, NULL, 1)).UTF8String);
		} else {
			printf("%s\n", text(guess((__bridge CFStringRef)arg(argv[2]))).UTF8String);
		}
	}
	return 0;
}
