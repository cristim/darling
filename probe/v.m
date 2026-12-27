// v.m CASE N: one process for each. Prints types, lengths and numbers, no text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
static void show(const char *n, id o) { printf("%s: ", n); if (!o) { puts("nil"); return; } BOOL s = [o isKindOfClass:[NSString class]]; NSUInteger digits = 0; if (s) for (NSUInteger i = 0; i < [o length]; i++) digits += [[NSCharacterSet decimalDigitCharacterSet] characterIsMember:[o characterAtIndex:i]]; printf("%s length %lu digits %lu\n", s ? "string" : [o isKindOfClass:NSClassFromString(@"OS_os_log")] ? "os_log" : "object", s ? (unsigned long)[o length] : 0, (unsigned long)digits); }
int main(int c, char **v) { @autoreleasepool {
	int k = atoi(v[1]); long n = atol(v[2]); void *m = dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_NOW); void *f = dlsym(m, "FormatTime"); char b[64];
	NSDate *d = [NSDate dateWithTimeIntervalSince1970:1000000000]; NSDateComponents *dc = [[NSDateComponents alloc] init]; [dc setHour:13]; [dc setMinute:7];
	snprintf(b, 64, "case %d %ld", k, n);
	if (k == 0) { id x = ((id (*)(long))dlsym(m, "MTLogForCategory"))(n); show(b, x); printf("same again %d, as 0 %d\n", x == ((id (*)(long))dlsym(m, "MTLogForCategory"))(n), x == ((id (*)(long))dlsym(m, "MTLogForCategory"))(0)); }
	if (k == 1) show(b, ((id (*)(double))f)(n));
	if (k == 2) show(b, ((id (*)(id))f)(d));
	if (k == 3) show(b, ((id (*)(id))f)(dc));
	if (k == 4) show(b, ((id (*)(id, id))f)(d, [NSTimeZone timeZoneForSecondsFromGMT:3600]));
	if (k == 5) show(b, ((id (*)(id, BOOL))f)(d, YES));
	if (k == 6) show(b, ((id (*)(id))f)(nil));
	if (k == 7) show(b, ((id (*)(id))f)(@(n)));
	if (k == 8) { ((void (*)(void))dlsym(m, "ResetTimeFormatter"))(); puts("reset returned"); }
	return 0; } }
