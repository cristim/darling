// Whether Mac Catalyst sees one JavaScriptCore at both paths.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { void *a = dlopen("/System/iOSSupport/System/Library/Frameworks/JavaScriptCore.framework/JavaScriptCore", RTLD_NOW), *b = dlopen("/System/Library/Frameworks/JavaScriptCore.framework/JavaScriptCore", RTLD_NOW);
	void *x = a ? dlsym(a, "OBJC_CLASS_$_JSValue") : 0, *y = b ? dlsym(b, "OBJC_CLASS_$_JSValue") : 0; printf("opened %d %d class %d %d same class %d same handle %d\n", !!a, !!b, !!x, !!y, x == y, a == b); return 0; }
