#import <CloudKit/CloudKit.h>
#include <dlfcn.h>
static NSError *e(NSInteger code, NSDictionary *i) { return [NSError errorWithDomain:CKErrorDomain code:code userInfo:i]; }
static NSError *after(NSInteger code, double s) { return e(code, @{ CKErrorRetryAfterKey : @(s) }); }
static NSError *part(NSDictionary *d) { return e(2, @{ CKPartialErrorsByItemIDKey : d }); }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); double (*d)(id) = dlsym(RTLD_DEFAULT, "CKRetryAfterSecondsForError"); unsigned long (*r)(id) = dlsym(RTLD_DEFAULT, "CKCanRetryForError");
	struct { const char *n; NSError *o; } v[] = { { "none and 9", part(@{ @"a" : e(6, nil), @"b" : after(6, 9) }) }, { "9 and none", part(@{ @"b" : e(6, nil), @"a" : after(6, 9) }) }, { "0 and 9", part(@{ @"a" : after(6, 0), @"b" : after(6, 9) }) }, { "-5 and 3", part(@{ @"a" : after(6, -5), @"b" : after(6, 3) }) }, { "own 2, inner none", e(2, @{ CKErrorRetryAfterKey : @2, CKPartialErrorsByItemIDKey : @{ @"a" : e(6, nil) } }) }, { "own 2, no items", e(2, @{ CKErrorRetryAfterKey : @2 }) } };
	for (size_t i = 0; i < sizeof v / sizeof *v; i++) @try { printf("P %s: retry %#lx, seconds %g\n", v[i].n, r(v[i].o), d(v[i].o)); } @catch (NSException *x) { printf("P %s raises %s %s\n", v[i].n, [[x name] UTF8String], [[x reason] UTF8String]); }
	} return 0; }
