// Calls functions by name, through hypotheses about their arguments. Every case runs in a process of its own.
#import <Foundation/Foundation.h>
#import <CFNetwork/CFNetwork.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
typedef const void *P;
#define F(ret, name, ...) ret (*name)(__VA_ARGS__) = (ret (*)(__VA_ARGS__))dlsym(RTLD_DEFAULT, #name)
#define CASE(title) for (int once = begin(title); once; once = 0, finish())
static int begin(const char *t) { printf("# %s\n", t); fflush(stdout); pid_t p = fork(); if (p == 0) { alarm(10); return 1; } int s = 0; waitpid(p, &s, 0); if (s) printf("  ended with status %d signal %d\n", WEXITSTATUS(s), WTERMSIG(s)); fflush(stdout); return 0; }
static void finish(void) { fflush(stdout); _exit(0); }
static const char *str(P s) { return s ? [NSString stringWithFormat:@"'%@'", (id)s].UTF8String : "NULL"; }
@interface NSURLRequest (SPI) - (P)_CFURLRequest; @end
@interface NSURLResponse (SPI) - (P)_CFURLResponse; @end
@interface NSURLCredential (SPI) - (id)_initWithCFURLCredential:(P)c; - (P)_CFURLCredential; @end
int main(void) { @autoreleasepool {
    F(P, CFURLCredentialCreate, P, P, P, P, int); F(int, CFURLCredentialGetPersistence, P); F(P, CFURLCredentialGetUsername, P); F(P, CFURLCredentialCopyPassword, P); F(int, CFURLCredentialContainsPassword, P);
    F(P, CFURLCredentialStorageCreate, P); F(P, CFURLCredentialStorageCopyCredentialsForProtectionSpace, P, P); F(P, CFURLCredentialStorageCopyDefaultCredentialForProtectionSpace, P, P);
    F(void, CFURLCredentialStorageSetCredentialForProtectionSpace, P, P, P); F(void, CFURLCredentialStorageSetDefaultCredentialForProtectionSpace, P, P, P);
    F(P, CFURLProtectionSpaceCreate, P, P, CFIndex, int, P, int);
    F(P, CFURLRequestCreateMutableCopy, P, P); F(P, CFURLRequestCopyHTTPHeaderFieldValue, P, P); F(void, CFURLRequestSetHTTPHeaderFieldValue, P, P, P); F(void, CFURLRequestAppendHTTPHeaderFieldValue, P, P, P);
    F(void, CFURLRequestSetMultipleHTTPHeaderFields, P, P); F(void, CFURLRequestSetShouldHandleHTTPCookies, P, int); F(int, CFURLRequestShouldHandleHTTPCookies, P);
    F(P, CFURLRequestCreateHTTPRequest, P, P, P, int, double, P); F(P, CFURLRequestCreateMutableHTTPRequest, P, P, P, int, double, P);
    F(P, CFURLRequestGetURL, P); F(P, CFURLRequestCopyHTTPRequestMethod, P); F(P, CFURLRequestCopyHTTPRequestBody, P); F(P, CFURLRequestCopyHTTPRequestBodyStream, P); F(double, CFURLRequestGetTimeoutInterval, P); F(int, CFURLRequestGetCachePolicy, P); F(P, CFURLRequestGetMainDocumentURL, P); F(P, CFURLRequestCopyAllHTTPHeaderFields, P);
    F(double, CFURLResponseGetExpirationTime, P);
    CASE("body parts") { F(P, CFURLRequestCopyHTTPRequestBodyParts, P); printf("  function %d\n", CFURLRequestCopyHTTPRequestBodyParts != NULL); CFHTTPMessageRef m = CFHTTPMessageCreateRequest(NULL, CFSTR("PUT"), (CFURLRef)[NSURL URLWithString:@"http://one.example/"], kCFHTTPVersion1_1); for (int b = 0; b < 2; b++) { if (b) CFHTTPMessageSetBody(m, (CFDataRef)[@"abc" dataUsingEncoding:4]); NSArray *a = @[[@"ab" dataUsingEncoding:4], [@"cd" dataUsingEncoding:4]]; P r = CFURLRequestCreateHTTPRequest(NULL, m, a, 0, 60.0, NULL); P back = CFURLRequestCopyHTTPRequestBodyParts ? CFURLRequestCopyHTTPRequestBodyParts(r) : NULL; P body = CFURLRequestCopyHTTPRequestBody(r); printf("  message body %d: parts equal to ours %d, body %ld\n", b, back && [a isEqual:(id)back], body ? CFDataGetLength(body) : -1); } }
    NSDateFormatter *f = [NSDateFormatter new]; f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]; f.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0]; f.dateFormat = @"EEE, dd MMM yyyy HH:mm:ss 'GMT'"; NSDate *now = [NSDate dateWithTimeIntervalSinceReferenceDate:floor([NSDate timeIntervalSinceReferenceDate])]; NSString *(^at)(double) = ^(double s) { return [f stringFromDate:[now dateByAddingTimeInterval:s]]; };
    NSArray *heads = @[@{@"Cache-Control": @"max-age=500, must-revalidate"}, @{@"Cache-Control": @"must-revalidate"}, @{@"Cache-Control": @"max-age=500, proxy-revalidate"}, @{@"Cache-Control": @"private, must-revalidate, max-age=500"}, @{@"Cache-Control": @"public, max-age=500"}, @{@"Cache-Control": @"max-age=\"500\""}, @{@"Cache-Control": @"max-age=-5"}, @{@"Cache-Control": @"max-age=abc"}, @{@"Cache-Control": @"max-age="}, @{@"Cache-Control": @"max-age"}, @{@"Cache-Control": @"max-age=500, max-age=100"}, @{@"Cache-Control": @"MAX-AGE=500"}, @{@"Cache-Control": @"max-age = 500"}, @{@"Cache-Control": @"no-cache=\"Set-Cookie\", max-age=500"}, @{@"Cache-Control": @"no-store, max-age=500"}, @{@"Cache-Control": @"max-age=5.5"}, @{@"Cache-Control": @"max-age=500", @"Pragma": @"no-cache"}, @{@"Pragma": @"other", @"Expires": at(600)}, @{@"Pragma": @"NO-CACHE", @"Expires": at(600)}, @{@"Cache-Control": @"public", @"Pragma": @"no-cache", @"Expires": at(600)}, @{@"Pragma": @"no-cache", @"Last-Modified": at(-1000)}, @{@"Cache-Control": @"must-revalidate", @"Last-Modified": at(-1000)}, @{@"Cache-Control": @"proxy-revalidate", @"Expires": at(600)}, @{@"Cache-Control": @"private", @"Expires": at(600)}, @{@"Cache-Control": @"public", @"Expires": at(600)}, @{@"Cache-Control": @"other", @"Expires": at(600)}, @{@"Cache-Control": @"max-age=abc", @"Last-Modified": at(-1000)}, @{@"Cache-Control": @"s-maxage=300", @"Expires": at(600)}, @{@"Cache-Control": @"", @"Expires": at(600)}];
    for (int i = 0; i < (int)heads.count; i++) CASE("expiration") { NSHTTPURLResponse *h = [[NSHTTPURLResponse alloc] initWithURL:[NSURL URLWithString:@"http://one.example/"] statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:heads[i]]; double e = CFURLResponseGetExpirationTime([h _CFURLResponse]); NSMutableArray *k = [NSMutableArray array]; for (NSString *n in [[heads[i] allKeys] sortedArrayUsingSelector:@selector(compare:)]) [k addObject:[n isEqualToString:@"Cache-Control"] ? heads[i][n] : n]; printf("  %d [%s]: now%+.2f\n", i, [k componentsJoinedByString:@"; "].UTF8String, e - now.timeIntervalSinceReferenceDate); }
} }
