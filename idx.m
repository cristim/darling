#import <Foundation/Foundation.h>
#include <stdio.h>
#define P(...) printf("IDX %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
int main(void)
{
	@autoreleasepool {
		NSDictionary *o = @{ @"a": @{ @"b": @[@"inner"] }, @"b": @[@"root"], @"x": @2, @"y": @1, @"z": @2 }, *n = @{ @"a": @{ @"b": @[@"inner"] } };
		for (NSString *f in @[@"a.b[0]", @"(a.b)[0]", @"x ** -y ** z", @"-x.y", @"x + $v := y + 1", @"-b[0]"])
			for (id t in @[o, n]) @try { NSExpression *e = [(NSComparisonPredicate *)[NSPredicate predicateWithFormat:[f stringByAppendingString:@" == 1"]] leftExpression]; P(@"%@ ==> %@ ==> %@", f, e, [e expressionValueWithObject:t context:[NSMutableDictionary dictionary]]); } @catch (NSException *x) { P(@"%@ raised %@ %@", f, x.name, x.reason); }
		P(@"end");
	}
	return 0;
}
