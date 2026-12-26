// Public runtime API only: what CloudKit adds to NSExpression and NSPredicate, and what CKExpressionValue returns.
#import <CloudKit/CloudKit.h>
#import <CoreLocation/CoreLocation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
@interface NSExpression (P)
- (id)CKExpressionValue;
@end
static void show(NSString *what, NSExpression *e) { @try { id v = [e CKExpressionValue]; printf("%-28s type %lu class %-26s -> %s %s\n", what.UTF8String, (unsigned long)e.expressionType, object_getClassName(e), v ? object_getClassName(v) : "nil", [[v description] UTF8String] ?: ""); } @catch (NSException *x) { printf("%-28s raised %s: %s\n", what.UTF8String, x.name.UTF8String, x.reason.UTF8String); } }
int main(void) { @autoreleasepool {
	for (NSString *n in @[@"NSExpression", @"NSPredicate", @"NSComparisonPredicate", @"NSCompoundPredicate", @"NSKeyPathExpression", @"NSConstantValueExpression", @"NSFunctionExpression", @"NSAggregateExpression", @"NSSelfExpression", @"NSVariableExpression"]) {
		Class c = NSClassFromString(n); unsigned k; Method *m = class_copyMethodList(c, &k);
		for (unsigned i = 0; i < k; i++) { Dl_info d; const char *s = sel_getName(method_getName(m[i])); if (!dladdr((void *)method_getImplementation(m[i]), &d) || !strstr(d.dli_fname, "CloudKit")) continue; printf("-[%s %s] %s\n", n.UTF8String, s, method_getTypeEncoding(m[i])); } }
	show(@"key path", [NSExpression expressionForKeyPath:@"name"]); show(@"nested key path", [NSExpression expressionForKeyPath:@"a.b"]);
	for (id v in @[@"text", @1, @1.5, NSDate.distantPast, [NSData data], @[@1, @2], NSNull.null, [[CKRecordID alloc] initWithRecordName:@"r"]]) show([@"constant " stringByAppendingString:NSStringFromClass([v class])], [NSExpression expressionForConstantValue:v]);
	show(@"constant nil", [NSExpression expressionForConstantValue:nil]); show(@"self", [NSExpression expressionForEvaluatedObject]);
	show(@"aggregate", [NSExpression expressionForAggregate:@[[NSExpression expressionForConstantValue:@1], [NSExpression expressionForConstantValue:@"x"]]]);
	show(@"aggregate key path", [NSExpression expressionForAggregate:@[[NSExpression expressionForKeyPath:@"k"]]]);
	show(@"variable", [NSExpression expressionForVariable:@"v"]); show(@"function", [NSExpression expressionForFunction:@"add:to:" arguments:@[[NSExpression expressionForConstantValue:@1], [NSExpression expressionForConstantValue:@2]]]);
	show(@"distance function", [NSExpression expressionWithFormat:@"distanceToLocation:fromLocation:(loc, %@)", [[CLLocation alloc] initWithLatitude:1 longitude:2]]);
	NSArray *f = @[@"name IN %@", @"%@ CONTAINS name", @"name = %@"]; for (NSString *s in f) { NSComparisonPredicate *p = (id)[NSPredicate predicateWithFormat:s, @[@"a", @"b"]]; show([s stringByAppendingString:@" left"], p.leftExpression); show([s stringByAppendingString:@" right"], p.rightExpression); }
	NSComparisonPredicate *p = (id)[NSPredicate predicateWithFormat:@"name IN {'a', 'b'}"]; show(@"literal aggregate", p.rightExpression);
	p = (id)[NSPredicate predicateWithFormat:@"name = TRUE AND a = 1"]; show(@"TRUE", ((NSComparisonPredicate *)((NSCompoundPredicate *)p).subpredicates[0]).rightExpression);
} return 0; }
