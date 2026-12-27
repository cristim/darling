#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
int main(void) { dlopen("/System/Library/PrivateFrameworks/Geode.framework/Geode", RTLD_NOW); const char *n[] = { "IPAEditOperation", "DGBrushStroke", "DGImageBuffer", "IPAOperation", "DGOperation" }; for (int i = 0; i < 5; i++) { const char *f = class_getImageName(objc_getClass(n[i])); printf("%s is in %s\n", n[i], f ? strrchr(f, '/') + 1 : "nothing"); } long (*r)(long) = dlsym(RTLD_DEFAULT, "IPAOrientationFromClockwiseRotation"); long a[] = { -1, -45, -89, -91, -135, -271, -450, 269, 359 }; printf("rotation -1 -45 -89 -91 -135 -271 -450 269 359 ="); for (int i = 0; i < 9; i++) printf(" %ld", r(a[i])); puts(""); return 0; }
