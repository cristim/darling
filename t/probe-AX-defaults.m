// Calls four documented getters of the Accessibility framework on an account whose settings were not changed.
#include <dlfcn.h>
#include <stdio.h>

int main(void)
{
	static const char *const names[] = { "AXAnimatedImagesEnabled", "AXPrefersHorizontalTextLayout",
		"AXPrefersActionSliderAlternative", "AXShowBordersEnabled" };
	if (!dlopen("/System/Library/Frameworks/Accessibility.framework/Accessibility", RTLD_NOW)) {
		printf("no framework: %s\n", dlerror());
		return 1;
	}
	setvbuf(stdout, NULL, _IONBF, 0);
	for (int pass = 1; pass <= 2; pass++)
		for (int i = 0; i < 4; i++) {
			signed char (*f)(void) = (signed char (*)(void))dlsym(RTLD_DEFAULT, names[i]);
			if (f)
				printf("pass %d: %s = %d\n", pass, names[i], f());
			else
				printf("pass %d: %s is not exported\n", pass, names[i]);
		}
	return 0;
}
