#import <Foundation/Foundation.h>
#include <stdio.h>
#define P(...) printf("PRC %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
static NSString *tree(id x)
{
	if ([x isKindOfClass:[NSCompoundPredicate class]]) { NSMutableArray *a = [NSMutableArray array]; for (id p in [x subpredicates]) [a addObject:tree(p)]; return [NSString stringWithFormat:@"%@{%@}", @[@"NOT", @"AND", @"OR"][[x compoundPredicateType]], [a componentsJoinedByString:@"; "]]; }
	if ([x isKindOfClass:[NSComparisonPredicate class]]) return [NSString stringWithFormat:@"cmp%lu(%@, %@)", (unsigned long)[x predicateOperatorType], tree([x leftExpression]), tree([x rightExpression])];
	if ([x isKindOfClass:[NSExpression class]]) switch ([x expressionType]) {
	case NSConstantValueExpressionType: return [NSString stringWithFormat:@"%@", [x constantValue]];
	case NSKeyPathExpressionType: return [NSString stringWithFormat:@"key(%@)", [x keyPath]];
	case NSFunctionExpressionType: { NSMutableArray *a = [NSMutableArray array]; for (id p in [x arguments]) [a addObject:tree(p)]; return [NSString stringWithFormat:@"%@(%@)", [x function], [a componentsJoinedByString:@", "]]; }
	default: return [NSString stringWithFormat:@"type%lu<%@>", (unsigned long)[x expressionType], x];
	}
	return [x description];
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		for (NSString *f in @[@"a == 1 OR b == 1 AND c == 1", @"a == 1 AND b == 1 OR c == 1", @"a == 1 AND b == 1 OR c == 1 AND d == 1", @"NOT a == 1 AND b == 1", @"NOT a == 1 OR b == 1", @"a == 1 AND NOT b == 1 OR c == 1", @"a == 1 && b == 1 || c == 1",
			@"a.b + 1 == 1", @"1 + a.b == 1", @"a.b * c.d + e.f == 1", @"a.b.c - 1 == 1", @"a.b ** 2 == 1", @"-a.b == 1", @"-a + b == 1", @"-a ** 2 == 1", @"a.b & 1 == 1", @"a.b | c.d == 1", @"a.b == c.d", @"a.b[0] == 1", @"a[0].b == 1", @"a.b[0].c + 1 == 1",
			@"1 + a[0] == 1", @"a[0] + 1 == 1", @"2 * a[0] == 1", @"a ** b[0] == 1", @"a[b + 1] == 1", @"a[0][1] == 1", @"(a[0]) + 1 == 1",
			@"a - b - c == 1", @"a / b / c == 1", @"a / b * c == 1", @"2 ** 3 ** 2 == 1", @"a + b * c ** d == 1", @"a * b + c == 1", @"a + b & c == 1", @"a & b + c == 1", @"a & b | c == 1", @"a | b & c == 1", @"a ^ b & c == 1", @"a | b ^ c == 1", @"a & b == 1", @"a << 1 == 1", @"~a == 1", @"~a + 1 == 1", @"~a.b == 1", @"~a[0] == 1",
			@"$v.b + 1 == 1", @"SELF.a + 1 == 1", @"a.@count + 1 == 1", @"a.@sum.b + 1 == 1", @"now() + a.b == 1", @"sqrt(a.b) + 1 == 1", @"a.b IN {1, 2}", @"a.b + 1 BETWEEN {1, 2}", @"ANY a.b == 1", @"$v := a + 2 == 1", @"$v := a[0] == 1", @"$v := (a[0]) == 1", @"$v := a == 1"])
			@try { NSPredicate *p = [NSPredicate predicateWithFormat:f]; P(@"%@ ==> %@ ==> %@", f, p, tree(p)); } @catch (NSException *x) { P(@"%@ ==> raised %@", f, x.name); }
		NSExpression *a = [NSExpression expressionForKeyPath:@"a"], *n = [NSExpression expressionForConstantValue:@2], *i = nil;
		@try { i = [(NSComparisonPredicate *)[NSPredicate predicateWithFormat:@"a[0] == 1"] leftExpression]; } @catch (NSException *x) { }
		for (NSString *f in @[@"add:to:", @"multiply:by:"]) P(@"index in %@: %@, %@", f, [NSExpression expressionForFunction:f arguments:@[i, n]], [NSExpression expressionForFunction:f arguments:@[n, i]]);
		P(@"not index: %@", [NSExpression expressionForFunction:@"onesComplement:" arguments:@[i]]);
		P(@"sum of not: %@", [NSExpression expressionForFunction:@"add:to:" arguments:@[[NSExpression expressionForFunction:@"onesComplement:" arguments:@[a]], n]]);
		P(@"sum of abs: %@", [NSExpression expressionForFunction:@"add:to:" arguments:@[[NSExpression expressionForFunction:@"abs:" arguments:@[a]], n]]);
		@try { P(@"one argument: %@", [NSExpression expressionForFunction:@"add:to:" arguments:@[a]]); } @catch (NSException *x) { P(@"one argument raised %@", x.name); }
		P(@"end");
	}
	return 0;
}
