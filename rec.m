// Public runtime API only: the entitlements of a signed application.
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#import <objc/runtime.h>
@interface NSObject (S) + (id)bundleRecordForCurrentProcess; - (id)entitlements; - (id)infoDictionary; - (id)objectForKey:(id)k ofClass:(Class)c; - (id)_expensiveDictionaryRepresentation; @end
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("P %s raised %s: %s\n", what, e.name.UTF8String, e.reason.UTF8String); }
static void list(const char *n) {}
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	id r = [objc_getClass("LSBundleRecord") bundleRecordForCurrentProcess]; list("LSPropertyList");
	for (id l in @[ [r entitlements], [r infoDictionary] ]) { TRY("list", printf("P %s: string %s; wrong class %s; missing %s; nil class %s\n", object_getClassName(l), [[l objectForKey:@"CFBundleIdentifier" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"CFBundleIdentifier" ofClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"nope" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"CFBundleIdentifier" ofClass:nil] description].UTF8String)); TRY("dict", printf("P   dictionary %s\n", [[[l _expensiveDictionaryRepresentation] description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String)); }
	TRY("ent", id l = [r entitlements]; printf("P right: %s; as string %s; as number %s\n", [[l objectForKey:@"org.example.right" ofClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"org.example.name" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"org.example.name" ofClass:[NSNumber class]] description].UTF8String));
	printf("P entitlements same object %d\n", [r entitlements] == [r entitlements]);
} return 0; }
