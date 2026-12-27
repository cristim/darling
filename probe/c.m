// c.m: constants, compared with one guess each. Prints only equal or not equal, never a value of macOS.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <string.h>
static void check(const char *f, const char *n, const void *guess, size_t size, const char *what) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; printf("%s: equal to %s %d\n", n, what, s ? !memcmp(s, guess, size) : -1); }
int main(void) { @autoreleasepool { long z[2] = {0, 0}; int iz[2] = {0, 0}, iu[2] = {1, 1}; CGRect u = CGRectMake(0, 0, 1, 1);
	check("NeutrinoCore", "NUPixelPointZero", z, 16, "integers 0 0"); check("NeutrinoCore", "NUPixelSizeZero", z, 16, "integers 0 0");
	check("Mondrian", "MOGridLocationZero", iz, 8, "32-bit 0 0"); check("Mondrian", "MOGridSizeUnit", iu, 8, "32-bit 1 1");
	check("PhotoFoundation", "PFRectUnit", &u, sizeof u, "CGRect 0 0 1 1");
	int inv[4] = {-1, -1, 0, 0}; check("Mondrian", "MOGridRectInvalid", inv, 16, "32-bit -1 -1 0 0");
	return 0; } }
