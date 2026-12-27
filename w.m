#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>
@interface NSObject (P)
@property (nonatomic, copy) NSDictionary *fields;
@property (nonatomic, copy) NSArray *thirdPartyDomains;
@property (nonatomic, copy, setter=_setCustomHeaderFields:) NSArray *_customHeaderFields;
@end
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
	id h = [NSClassFromString(@"_WKCustomHeaderFields") new]; [h setFields:@{ @"X-A": @"1" }]; [h setThirdPartyDomains:@[ @"d" ]]; id p = [WKWebpagePreferences new];
	[p _setCustomHeaderFields:@[ h ]]; id g = [p _customHeaderFields][0]; printf("WS same %d again same %d fields %lu domains %lu class %s\n", g == h, [p _customHeaderFields][0] == g, [g fields].count, [g thirdPartyDomains].count, object_getClassName(g));
	[h setFields:@{}]; printf("WS after emptying the original: %lu\n", [[p _customHeaderFields][0] fields].count);
	g = [p _customHeaderFields][0]; [g setFields:@{ @"X-A": @"1", @"X-B": @"2" }]; printf("WS after changing the returned one: %lu\n", [[p _customHeaderFields][0] fields].count);
	@try { [p _setCustomHeaderFields:nil]; printf("WS nil -> %d count %lu\n", [p _customHeaderFields] != nil, [p _customHeaderFields].count); } @catch (id e) { printf("WS nil raises\n"); }
} return 0; }
