#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <stdio.h>
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore", RTLD_NOW); void *f = dlsym(RTLD_DEFAULT, "_UISheetFormSize"); int w = atoi(argv[1]);
	if (w == 0) { CGSize s = ((CGSize (*)(void))f)(); printf("B2 form size %g %g\n", s.width, s.height); }
	if (w == 1) { double *d = f; printf("B2 form size as data %g %g\n", d[0], d[1]); }
	return 0; }
