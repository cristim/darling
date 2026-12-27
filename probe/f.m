// f CASE: which argument SCRDisplayTextFontIndexForFontSize takes. Only indexes for sizes far outside a font menu are printed.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int k = atoi(v[1]); void *h = dlopen("/System/Library/PrivateFrameworks/ScreenReader.framework/ScreenReader", RTLD_NOW), *f = dlsym(h, "SCRDisplayTextFontIndexForFontSize");
	double d[] = { -1, 0, 1e6 }; for (int i = 0; i < 3; i++) { long r = 0;
		if (k == 0) r = ((long (*)(double))f)(d[i]); if (k == 1) r = ((long (*)(float))f)((float)d[i]); if (k == 2) r = ((long (*)(long))f)((long)d[i]); if (k == 3) r = ((long (*)(id))f)(@(d[i])); if (k == 4) r = ((long (*)(id))f)(nil);
		printf("argument kind %d size %g: long %ld int %d\n", k, d[i], r, (int)r); } return 0; } }
