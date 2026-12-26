// Public runtime API only: what CKInternalError is and what its error makers return.
#import <CloudKit/CloudKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
static void list(const char *n) { Class c = objc_getClass(n); if (!c) { printf("P no class %s\n", n); return; } printf("P class %s super %s image %s\n", n, class_getName(class_getSuperclass(c)), class_getImageName(c)); for (int meta = 0; meta < 2; meta++) { unsigned k; Method *m = class_copyMethodList(meta ? object_getClass(c) : c, &k); for (unsigned i = 0; i < k; i++) printf("P   %c%s %s\n", meta ? '+' : '-', sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); } }
static void show(const char *what, NSError *e) { if (!e) { printf("P %s: nil\n", what); return; } printf("P %s: %s kind of NSError %d domain %s code %ld description %s; localized %s; userInfo %s\n", what, object_getClassName(e), [e isKindOfClass:[NSError class]], e.domain.UTF8String, (long)e.code, e.description.UTF8String, e.localizedDescription.UTF8String, e.userInfo.description.UTF8String); }
@interface NSObject (E) + (id)errorWithCode:(long)c format:(NSString *)f, ...; + (id)errorWithCode:(long)c userInfo:(id)u format:(NSString *)f, ...; + (id)errorWithCode:(long)c error:(NSError *)e format:(NSString *)f, ...; @end
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *x) { printf("P %s raised %s: %s\n", what, x.name.UTF8String, x.reason.UTF8String); }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	list("CKInternalError"); list("CKPrettyError"); Class c = objc_getClass("CKInternalError");
	for (NSNumber *code in @[ @0, @1, @1000, @1002, @1005, @1014, @1017, @2000, @2003, @2011, @3000, @4000, @5000, @9999 ]) TRY("make", char b[64]; snprintf(b, sizeof b, "code %ld", code.longValue); show(b, [c errorWithCode:code.longValue format:@"text %d %@", 7, @"x"]));
	TRY("nil format", show("nil format", [c errorWithCode:1 format:nil]));
	TRY("no arguments", show("no arguments", [c errorWithCode:1 format:@"plain"]));
	printf("P CKErrorDomain %s\n", CKErrorDomain.UTF8String);
} return 0; }
