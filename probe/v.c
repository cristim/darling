// The value of one exported number that Music and TV import, read before anything else runs. 8 bytes, as a double.
#include <dlfcn.h>
#include <stdio.h>
int main(void) { void *m = dlopen("/System/Library/PrivateFrameworks/AMPDesktopUI.framework/AMPDesktopUI", RTLD_NOW); const double *p = m ? dlsym(m, "kAMPModalSheetMargin") : 0; if (!p) { puts("kAMPModalSheetMargin missing"); return 1; } printf("kAMPModalSheetMargin %.17g\n", *p); return 0; }
