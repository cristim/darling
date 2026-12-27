// The value of one scalar variable that Books imports: only its name and value are printed.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) {
	void *lib = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/UIAccessibility.framework/UIAccessibility", RTLD_NOW);
	const uint64_t *v = lib ? dlsym(lib, "UIAccessibilityTraitTextEntry") : NULL;
	if (!v) { puts("missing"); return 1; }
	printf("UIAccessibilityTraitTextEntry 0x%llx\n", *v); return 0;
}
