// The values of ten constants that Maps imports. A value is read only when its address is inside __TEXT,__const of the
// framework; the output is the name, inside or outside, and the value.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
#include <string.h>
int main(void) {
	void *lib = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/MapsUI.framework/MapsUI", RTLD_NOW);
	if (!lib) { puts(dlerror()); return 1; }
	const char *names[] = { "kMUPlaceHorizontalMarginSpacing", "kMUPlaceHorizontalStackSpacing", "kMUPlacePlatterPadding", "kMUPlaceSystemSpacing", "MUBendableGrabberViewDefaultHeight", "MUBendableGrabberViewDefaultMaximumAngle", "MUBendableGrabberViewDefaultWidth", "MUPlacePlatterCornerRadius", "MUPlaceSectionHeaderLeadingSpacingForInitialOffset", "kRichPreviewSnapshotSize" };
	for (int i = 0; i < 10; i++) {
		int bytes = i == 9 ? 16 : 8;
		const char *p = dlsym(lib, names[i]); Dl_info info; unsigned long size = 0;
		if (!p || !dladdr(p, &info)) { printf("%s missing\n", names[i]); continue; }
		const char *s = (const char *)getsectiondata(info.dli_fbase, "__TEXT", "__const", &size);
		if (!s || p < s || p + bytes > s + size) { printf("%s outside\n", names[i]); continue; }
		double v[2] = { 0, 0 }; memcpy(v, p, bytes); printf("%s inside %.17g", names[i], v[0]); if (bytes == 16) printf(" %.17g", v[1]); puts("");
	}
	return 0;
}
