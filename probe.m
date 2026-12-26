// Public API only: how long what an NSError hands out lives, and whether empty collections are shared objects.
#import <objc/runtime.h>
#import <Foundation/Foundation.h>
static int gone;
@interface Watched : NSObject @end
@implementation Watched - (void)dealloc { gone++; [super dealloc]; } @end
@interface SubError : NSError @end
@implementation SubError @end
@interface InitError : NSError { @public int calls; } @end
@implementation InitError - (instancetype)initWithDomain:(NSString *)d code:(NSInteger)c userInfo:(NSDictionary *)i { if ((self = [super initWithDomain:d code:c userInfo:i])) calls = 7; return self; } @end
static NSError *make(Class c, NSString *key) { NSError *e; @autoreleasepool { e = [[c alloc] initWithDomain:@"d" code:1 userInfo:[NSDictionary dictionaryWithObject:[[Watched new] autorelease] forKey:key]]; } return e; }
int main(void) { setvbuf(stdout, 0, _IONBF, 0);
	for (Class c in @[ [NSError class], [SubError class] ]) {
		const char *n = class_getName(c);
		gone = 0; @autoreleasepool { NSError *e = make(c, @"w"); [e release]; printf("P %s, nothing asked: freed at release %d\n", n, gone); }
		gone = 0; @autoreleasepool { NSError *e = make(c, @"w"); (void)[e userInfo]; [e release]; printf("P %s, userInfo asked: freed at release %d", n, gone); } printf(", after the pool %d\n", gone);
		gone = 0; @autoreleasepool { NSError *e = make(c, NSRecoveryAttempterErrorKey); (void)[e recoveryAttempter]; [e release]; printf("P %s, recoveryAttempter asked: freed at release %d", n, gone); } printf(", after the pool %d\n", gone);
		gone = 0; @autoreleasepool { NSError *e = make(c, @"w"); (void)[e domain]; (void)[e code]; [e release]; printf("P %s, domain and code asked: user info freed at release %d\n", n, gone); }
	}
	@autoreleasepool { NSMutableString *m = [[NSMutableString alloc] initWithString:@"a domain that is long enough to be a real object"]; NSError *e = [[NSError alloc] initWithDomain:m code:1 userInfo:nil]; [m release]; NSString *d = [e domain]; NSUInteger before = [d retainCount]; printf("P domain retain count after one call %lu", before); (void)[e domain]; printf(", after another %lu\n", [d retainCount]); [e release]; }
	@autoreleasepool { InitError *e = [InitError errorWithDomain:@"d" code:1 userInfo:nil]; e->calls = 9; InitError *k = [[e copy] autorelease]; printf("P copy of a subclass with its own init: %s calls %d\n", object_getClassName(k), k->calls); }
	@autoreleasepool { NSDictionary *a = [NSDictionary dictionary], *b = [[NSDictionary new] autorelease], *f = @{}, *g = [NSDictionary dictionaryWithDictionary:[NSMutableDictionary dictionary]]; printf("P empty dictionary %s: dictionary==new %d ==@{} %d ==copy of empty %d retainCount %lu\n", object_getClassName(a), a == b, a == f, a == g, [a retainCount]);
		id x = [[NSMutableDictionary dictionary] copy]; printf("P copy of an empty mutable dictionary %s shared %d\n", object_getClassName(x), x == a); }
	return 0; }
