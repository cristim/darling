// Public API only: CFDictionary functions on dictionaries that are not CF's own.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
@interface Own : NSDictionary @end
@implementation Own
- (NSUInteger)count { return 3; }
- (id)objectForKey:(id)key { return [key isEqual:@"a"] || [key isEqual:@"b"] ? [NSMutableString stringWithString:@"v"] : [key isEqual:@"c"] ? @"w" : nil; }
- (NSEnumerator *)keyEnumerator { return [@[ @"a", @"b", @"c" ] objectEnumerator]; }
@end
int main(void) { setvbuf(stdout, 0, _IONBF, 0);
	NSDictionary *all[] = { [NSDictionary dictionary], @{}, @{ @"a" : @"v", @"b" : @"v", @"c" : @"w" }, [[Own new] autorelease] };
	for (int i = 0; i < 4; i++) { CFDictionaryRef d = (CFDictionaryRef)all[i];
		@try { printf("P %s: contains v %d x %d, count of v %ld x %ld\n", object_getClassName(all[i]), CFDictionaryContainsValue(d, CFSTR("v")), CFDictionaryContainsValue(d, CFSTR("x")), CFDictionaryGetCountOfValue(d, CFSTR("v")), CFDictionaryGetCountOfValue(d, CFSTR("x"))); } @catch (NSException *e) { printf("P %s raised %s\n", object_getClassName(all[i]), e.reason.UTF8String); }
		@try { printf("P   containsKey a %d, count of key a %ld z %ld, responds containsObject: %d countForObject: %d\n", CFDictionaryContainsKey(d, CFSTR("a")), CFDictionaryGetCountOfKey(d, CFSTR("a")), CFDictionaryGetCountOfKey(d, CFSTR("z")), [all[i] respondsToSelector:@selector(containsObject:)], [all[i] respondsToSelector:@selector(countForObject:)]); } @catch (NSException *e) { printf("P   raised %s\n", e.reason.UTF8String); } }
	return 0; }
