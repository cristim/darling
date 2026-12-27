// q.m CASE: public constants of numbers, and functions that take a number or a color. Prints numbers, lengths and equality, never a text.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
static void *lib(const char *p) { void *m = dlopen(p, RTLD_NOW); if (!m) puts("no library"); return m; }
int main(int c, char **v) { @autoreleasepool { setbuf(stdout, NULL); int k = atoi(v[1]);
	if (k == 0) { void *m = lib("/System/Library/Frameworks/ClassKit.framework/ClassKit"), *a = dlsym(m, "CLSContextThumbnailMaximumAllowedDimension"); if (a) printf("thumbnail %g\n", *(double *)a); id *s = dlsym(m, "CLSPredicateKeyPathParent"); if (s) printf("parent length %lu equal %d\n", (unsigned long)[*s length], [*s isEqual:@"parent"]); }
	if (k == 1) { void *m = lib("/System/Library/PrivateFrameworks/Portrait.framework/Portrait"); BOOL (*f)(uint32_t) = dlsym(m, "PTGroupIDIsValid"); if (!f) return 1; static const uint32_t t[] = { 0, 1, 2, 3, 100, 0x7fffffff, 0x80000000, 0xfffffffe, 0xffffffff }; for (int i = 0; i < 9; i++) printf("group %#x %d\n", t[i], f(t[i])); }
	if (k == 2 || k == 3 || k == 4) { void *m = lib("/System/Library/PrivateFrameworks/UIKitServices.framework/UIKitServices"); CGFloat (*f)(CGColorRef) = dlsym(m, "UISColorLuminance"); if (!f) { puts("no function"); return 1; }
		if (k == 3) { printf("luminance nil %.9g\n", f(NULL)); return 0; }
		static const CGFloat t[][4] = { { 0, 0, 0, 1 }, { 1, 1, 1, 1 }, { 1, 0, 0, 1 }, { 0, 1, 0, 1 }, { 0, 0, 1, 1 }, { .5, .5, .5, 1 }, { .2, .4, .6, 1 }, { 1, 1, 1, .5 }, { 1, 0, 0, 0 } };
		if (k == 2) for (int i = 0; i < 9; i++) { CGColorRef a = CGColorCreateSRGB(t[i][0], t[i][1], t[i][2], t[i][3]); printf("luminance %g %g %g %g = %.9g\n", t[i][0], t[i][1], t[i][2], t[i][3], f(a)); }
		if (k == 4) for (int i = 0; i < 3; i++) printf("luminance gray %g = %.9g\n", i * .5, f(CGColorCreateGenericGray(i * .5, 1))); }
	return 0; } }
