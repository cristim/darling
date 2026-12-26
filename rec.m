// Public runtime API only: the entitlements of a signed application.
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#import <objc/runtime.h>
@interface NSObject (S) + (id)bundleRecordForCurrentProcess; - (id)entitlements; - (id)infoDictionary; - (id)objectForKey:(id)k ofClass:(Class)c; - (id)_expensiveDictionaryRepresentation; @end
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("P %s raised %s: %s\n", what, e.name.UTF8String, e.reason.UTF8String); }
static void list(const char *n) {}
@interface NSObject (L) - (id)initWithURL:(NSURL *)u allowPlaceholder:(BOOL)a error:(NSError **)e; - (id)objectForKey:(id)k ofClass:(Class)c valuesOfClass:(Class)v; - (id)objectsForKeys:(id)k; @end
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	for (NSString *path in @[ @"/tmp/signed.app", @"/tmp/other.app", @"/System/Applications/TextEdit.app" ]) TRY("app", NSError *e = nil; id r = [[objc_getClass("LSApplicationRecord") alloc] initWithURL:[NSURL fileURLWithPath:path] allowPlaceholder:NO error:&e]; id l = [r entitlements];
		printf("P %s: %s, %s; right number %s string %s; name string %s number %s nil class %s\n", path.UTF8String, object_getClassName(r), object_getClassName(l), [[l objectForKey:@"org.example.right" ofClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"org.example.right" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"org.example.name" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"org.example.name" ofClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"org.example.name" ofClass:nil] description].UTF8String);
		id sb = [l objectForKey:@"com.apple.security.app-sandbox" ofClass:[NSNumber class]]; printf("P   sandbox %s; same list %d; dictionary %s\n", [sb description].UTF8String, [r entitlements] == l, [[[l _expensiveDictionaryRepresentation] description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String);
		printf("P   list of strings %s; of numbers %s; of anything %s\n", [[l objectForKey:@"org.example.list" ofClass:[NSArray class] valuesOfClass:[NSString class]] description].UTF8String, [[l objectForKey:@"org.example.list" ofClass:[NSArray class] valuesOfClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"org.example.list" ofClass:[NSArray class]] description].UTF8String));
} return 0; }
