// Public runtime API only: when an NSError lets go of its user info, and what copying one gives.
#import <Foundation/Foundation.h>
static int gone;
@interface Watched : NSObject @end
@implementation Watched - (void)dealloc { gone++; [super dealloc]; } @end
@interface SubError : NSError { @public int extra; } @end
@implementation SubError @end
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *x) { printf("P %s raised %s: %s\n", what, x.name.UTF8String, x.reason.UTF8String); }
static NSDictionary *info(void) { return @{ @"w" : [[Watched new] autorelease], NSLocalizedDescriptionKey : @"text" }; }
int main(void) { setvbuf(stdout, 0, _IONBF, 0);
	@autoreleasepool { [NSError errorWithDomain:@"d" code:1 userInfo:info()]; } printf("P NSError freed its value: %d\n", gone); gone = 0;
	@autoreleasepool { [SubError errorWithDomain:@"d" code:1 userInfo:info()]; } printf("P subclass freed its value: %d\n", gone); gone = 0;
	@autoreleasepool { [(id)CFErrorCreate(NULL, CFSTR("d"), 1, (CFDictionaryRef)info()) release]; } printf("P CFError freed its value: %d\n", gone); gone = 0;
	@autoreleasepool { NSError *e = [NSError errorWithDomain:@"d" code:1 userInfo:info()]; NSError *c = [[e copy] autorelease]; printf("P NSError copy: same %d class %s equal %d\n", c == e, object_getClassName(c), [c isEqual:e]);
		SubError *s = [SubError errorWithDomain:@"d" code:2 userInfo:info()]; s->extra = 5; SubError *t = [[s copy] autorelease]; printf("P subclass copy: same %d class %s equal %d extra %d\n", t == s, object_getClassName(t), [t isEqual:s], [t isKindOfClass:[SubError class]] ? t->extra : -1);
		SubError *z = [[s copyWithZone:nil] autorelease]; printf("P subclass copyWithZone: same %d\n", z == s);
		id f = [(id)CFErrorCreate(NULL, CFSTR("d"), 3, (CFDictionaryRef)info()) autorelease]; id g = [[f copy] autorelease]; printf("P CFError %s copy: same %d class %s\n", object_getClassName(f), f == g, object_getClassName(g)); }
	printf("P after copies freed: %d of 3\n", gone); gone = 0;
	@autoreleasepool { NSMutableDictionary *m = [[info() mutableCopy] autorelease]; NSError *e = [NSError errorWithDomain:@"d" code:1 userInfo:m]; [m removeAllObjects]; printf("P user info is a copy: %d\n", [e.userInfo count] == 2); NSError *n = [NSError errorWithDomain:@"d" code:1 userInfo:nil]; printf("P nil user info gives: %s\n", n.userInfo.description.UTF8String); }
	TRY("nil domain", NSError *e = [NSError errorWithDomain:nil code:1 userInfo:nil]; printf("P nil domain: %s domain %s\n", object_getClassName(e), e.domain.UTF8String));
	TRY("new", NSError *e = [[NSError new] autorelease]; printf("P new: %s domain %s\n", object_getClassName(e), e.domain.UTF8String));
	return 0; }
