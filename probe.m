#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
#define SHOW(e) do { @try { id v_ = (e); printf("P %s = %s <%s>\n", #e, [[v_ description] UTF8String], v_ ? class_getName(object_getClass(v_)) : "nil"); } @catch (NSException *x) { printf("P %s raised %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
static void list(Class c) {
	if (!c) return;
	printf("P class %s : %s\n", class_getName(c), class_getSuperclass(c) ? class_getName(class_getSuperclass(c)) : "-");
	unsigned n; Protocol *__unsafe_unretained *p = class_copyProtocolList(c, &n); for (unsigned i = 0; i < n; i++) printf("P   <%s>\n", protocol_getName(p[i]));
	Method *m = class_copyMethodList(object_getClass(c), &n); for (unsigned i = 0; i < n; i++) printf("P   +%s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i]));
	m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) printf("P   -%s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i]));
}
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	printf("P load %d\n", dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW) != 0);
	Class B = objc_getClass("AMSBag"); list(B); list(objc_getClass("AMSBagValue")); list(objc_getClass("AMSBagFrozenValue"));
	id (*make)(id, SEL, id, id) = (void *)objc_msgSend; SEL s = sel_registerName("bagForProfile:profileVersion:");
	id a = make(B, s, @"News", @"1"), b = make(B, s, @"News", @"1"), c = make(B, s, @"Other", @"1");
	SHOW(a); printf("P same object %d, other profile same %d, equal %d\n", a == b, a == c, [a isEqual:b]);
	SHOW([a valueForKey:@"profile"]); SHOW([a valueForKey:@"profileVersion"]); SHOW([a valueForKey:@"expirationDate"]); SHOW(@([[a valueForKey:@"expired"] boolValue])); SHOW([a valueForKey:@"processInfo"]);
	for (NSString *k in @[ @"stringForKey:", @"boolForKey:", @"integerForKey:", @"doubleForKey:", @"arrayForKey:", @"dictionaryForKey:", @"URLForKey:" ]) { SEL q = NSSelectorFromString(k); if (![a respondsToSelector:q]) { printf("P no -%s\n", k.UTF8String); continue; } id v = ((id (*)(id, SEL, id))objc_msgSend)(a, q, @"darling-no-such-key"); printf("P -%s gives %s\n", k.UTF8String, v ? class_getName(object_getClass(v)) : "nil"); SHOW([v valueForKey:@"key"]); SHOW([v valueForKey:@"valueType"]); }
	SHOW(make(B, s, nil, @"1")); SHOW(make(B, s, @"News", nil)); }
	return 0; }
