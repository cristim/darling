// Constants of CallHistory. Strings are only compared with guesses (length, equal or not). Integers in __TEXT,__const are printed. No text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
int main(void) { @autoreleasepool { void *m = NULL;
	for (NSString *l in [[NSString stringWithContentsOfFile:@"list.txt" encoding:4 error:NULL] componentsSeparatedByString:@"\n"]) { @autoreleasepool {
		NSArray *f = [l componentsSeparatedByString:@"\t"]; if (f.count < 2 || [f[1] hasPrefix:@"_OBJC"]) continue; if (!m) m = dlopen([f[0] UTF8String], RTLD_NOW);
		NSString *n = [f[1] substringFromIndex:1]; const char *N = [n UTF8String]; void *p = dlsym(m, N); Dl_info i; if (!p || !dladdr(p, &i)) { printf("%s missing\n", N); continue; }
		unsigned long z = 0; char *c = (char *)getsectiondata(i.dli_fbase, "__TEXT", "__const", &z); if (c && (char *)p >= c && (char *)p + 8 <= c + z) { printf("%s inside __TEXT,__const: 4 bytes as integer %d, 8 bytes %lld\n", N, *(int *)p, *(long long *)p); continue; }
		void *q = *(void **)p; if (!q || !dladdr(q, &i)) { printf("%s outside, holds no address of a constant\n", N); continue; }
		id o = q; if ([o isKindOfClass:[NSNumber class]]) { printf("%s holds a number object\n", N); continue; } if (![o isKindOfClass:[NSString class]]) { printf("%s holds another object\n", N); continue; }
		NSMutableArray *g = [NSMutableArray arrayWithObject:n]; NSString *s = n; for (NSString *x in @[ @"kCHCallOccurrence", @"kCHCoalescingStrategy", @"kCHServiceProvider", @"kCHCall", @"kCH", @"k" ]) if ([n hasPrefix:x]) { NSString *r = [n substringFromIndex:x.length]; [g addObject:r]; if ([r hasSuffix:@"Key"]) { r = [r substringToIndex:r.length - 3]; [g addObject:r]; } [g addObject:[[[r substringToIndex:1] lowercaseString] stringByAppendingString:[r substringFromIndex:1]]]; [g addObject:[r lowercaseString]]; }
		[g addObjectsFromArray:@[ @"com.apple.FaceTime", @"com.apple.Telephony", @"com.apple.telephony" ]];
		const char *hit = "no guess equal"; char b[160]; for (NSString *x in g) if ([o isEqualToString:x]) { snprintf(b, 160, "equal to the guess %s", [x UTF8String]); hit = b; }
		printf("%s length %lu %s\n", N, (unsigned long)[o length], hit); fflush(stdout); } }
	puts("all done"); return 0; } }
