#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
@interface Overriding : NSObject @end
@implementation Overriding - (BOOL)isKindOfClass:(Class)c { return YES; } @end
@interface Denying : NSArray @end
@implementation Denying - (NSUInteger)count { return 0; } - (id)objectAtIndex:(NSUInteger)i { return nil; } - (BOOL)isKindOfClass:(Class)c { return NO; } @end
@interface Proxy : NSProxy { @public id target; } @end
@implementation Proxy - (NSMethodSignature *)methodSignatureForSelector:(SEL)s { return [target methodSignatureForSelector:s]; } - (void)forwardInvocation:(NSInvocation *)i { [i invokeWithTarget:target]; } @end
@interface Plain : NSObject @end
@implementation Plain @end
static const char *asked;
@interface Claims : NSObject @end
@implementation Claims
- (BOOL)isNSArray__ { asked = "isNSArray__"; return YES; }
- (BOOL)isNSAttributedString__ { asked = "isNSAttributedString__"; return YES; }
- (BOOL)isNSCFConstantString__ { asked = "isNSCFConstantString__"; return YES; }
- (BOOL)isNSData__ { asked = "isNSData__"; return YES; }
- (BOOL)isNSDate__ { asked = "isNSDate__"; return YES; }
- (BOOL)isNSDictionary__ { asked = "isNSDictionary__"; return YES; }
- (BOOL)isNSNumber__ { asked = "isNSNumber__"; return YES; }
- (BOOL)isNSObject__ { asked = "isNSObject__"; return YES; }
- (BOOL)isNSOrderedSet__ { asked = "isNSOrderedSet__"; return YES; }
- (BOOL)isNSSet__ { asked = "isNSSet__"; return YES; }
- (BOOL)isNSString__ { asked = "isNSString__"; return YES; }
- (BOOL)isNSURL__ { asked = "isNSURL__"; return YES; }
- (BOOL)isNSValue__ { asked = "isNSValue__"; return YES; }
@end
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
	const char *names[] = { "NSArray", "NSAttributedString", "NSCFConstantString", "NSData", "NSDate", "NSDictionary", "NSNumber", "NSObject", "NSOrderedSet", "NSSet", "NSString", "NSURL", "NSValue" };
	Proxy *ps = [Proxy alloc]; ps->target = @"target"; Proxy *pn = [Proxy alloc]; pn->target = @5;
	NSMutableString *built = [NSMutableString stringWithString:@"built"];
	struct { const char *n; id o; } objects[] = {
		{ "nil", nil }, { "constant string", @"constant" }, { "CFSTR", (id)CFSTR("cf") }, { "short string", [NSString stringWithFormat:@"%d", 7] }, { "long string", [NSString stringWithFormat:@"a rather long string %d", 7] }, { "mutable string", built },
		{ "CFString", [(id)CFStringCreateWithCString(NULL, "a CFString that is long", kCFStringEncodingUTF8) autorelease] },
		{ "number", @5 }, { "big number", @(1ull << 62) }, { "double", @1.5 }, { "true", @YES }, { "decimal", [NSDecimalNumber one] }, { "value", [NSValue valueWithRange:NSMakeRange(1, 2)] },
		{ "array", @[ @1 ] }, { "empty array", @[] }, { "mutable array", [NSMutableArray array] }, { "dictionary", @{ @1 : @2 } }, { "mutable dictionary", [NSMutableDictionary dictionary] }, { "set", [NSSet setWithObject:@1] }, { "counted set", [NSCountedSet set] },
		{ "ordered set", [NSOrderedSet orderedSetWithObject:@1] }, { "data", [NSData dataWithBytes:"x" length:1] }, { "mutable data", [NSMutableData data] }, { "date", [NSDate date] }, { "url", [NSURL URLWithString:@"http://a/"] },
		{ "attributed", [[[NSAttributedString alloc] initWithString:@"a"] autorelease] }, { "mutable attributed", [[[NSMutableAttributedString alloc] initWithString:@"a"] autorelease] }, { "null", [NSNull null] },
		{ "plain", [[Plain new] autorelease] }, { "says yes", [[Overriding new] autorelease] }, { "says no (NSArray)", [[Denying new] autorelease] }, { "proxy of string", ps }, { "proxy of number", pn }, { "claims", [[Claims new] autorelease] },
		{ "class NSString", (id)[NSString class] }, { "class NSObject", (id)[NSObject class] }, { "metaclass", (id)object_getClass([NSObject class]) }, { "CFUUID", [(id)CFUUIDCreate(NULL) autorelease] }, { "block", ^{ } } };
	for (size_t f = 0; f < sizeof names / sizeof *names; f++) {
		char s[60]; snprintf(s, sizeof s, "_NSIs%s", names[f]); unsigned long (*is)(id) = dlsym(RTLD_DEFAULT, s); Dl_info i = {0}; if (is) dladdr(is, &i);
		printf("P %s %s in %s\n", s, is ? "found" : "missing", i.dli_fname ? strrchr(i.dli_fname, '/') + 1 : "-"); if (!is) continue;
		Class c = objc_getClass(names[f]); printf("P %s yes:", s);
		for (size_t k = 0; k < sizeof objects / sizeof *objects; k++) if (is(objects[k].o)) printf(" [%s %#lx]", objects[k].n, is(objects[k].o)); printf("\n");
		asked = "nothing"; is([[Claims new] autorelease]); printf("P %s asks %s; NSObject has isNS%s__: %d\n", s, asked, names[f] + 2, [NSObject instancesRespondToSelector:sel_registerName([[NSString stringWithFormat:@"is%s__", names[f]] UTF8String])]);
		if (!c) continue; printf("P %s differs from the class chain:", s);
		for (size_t k = 0; k < sizeof objects / sizeof *objects; k++) { bool k1 = false; for (Class d = object_getClass(objects[k].o); d; d = class_getSuperclass(d)) if (d == c) k1 = true; if (k1 != ((is(objects[k].o) & 0xff) != 0)) printf(" [%s]", objects[k].n); } printf("\n");
	}
	printf("P end\n"); }
	return 0; }
