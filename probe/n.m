// n.m: four number constants that an application imports. Prints name and value only, and only if they are in the read-only constants.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
static void show(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); const uint8_t *s = m ? dlsym(m, n) : NULL; Dl_info i; unsigned long size = 0; if (!s || !dladdr(s, &i)) { printf("%s missing\n", n); return; }
	const uint8_t *c = getsectiondata(i.dli_fbase, "__TEXT", "__const", &size); if (!c || s < c || s + 8 > c + size) { printf("%s: not in the constants, left out\n", n); return; }
	printf("%s: as an integer %ld, as a double %g\n", n, *(const long *)s, *(const double *)s); }
int main(void) { show("LibraryRepair", "LRRepairNeededCode"); show("Mondrian", "kMOMediaItemThumbnailResolutionLow"); show("Mondrian", "kMOMediaItemThumbnailResolutionNatural"); show("Mondrian", "kRecommendedVisibleContentPreparationWaitDelay"); return 0; }
