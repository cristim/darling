#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
int main(void) { dlopen("/System/Library/PrivateFrameworks/Geode.framework/Geode", RTLD_NOW); const char *n[] = { "IPAEditOperation", "DGBrushStroke", "DGImageBuffer", "IPAOperation", "DGOperation" }; for (int i = 0; i < 5; i++) { const char *f = class_getImageName(objc_getClass(n[i])); printf("%s is in %s\n", n[i], f ? strrchr(f, '/') + 1 : "nothing"); } return 0; }
