// CFLAGS: -O1 -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null
// A program with a __RESTRICT section may load a library with @loader_path, but not with @executable_path (macOS 26).
#include <dlfcn.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
	char self[PATH_MAX], real[PATH_MAX], up[PATH_MAX] = "", path[2 * PATH_MAX];
	uint32_t size = sizeof self;
	int failed = 0;

	if (_NSGetExecutablePath(self, &size) != 0 || !realpath(self, real)) { puts("FAIL: setup"); return 1; }
	for (char *p = strchr(real + 1, '/'); p; p = strchr(p + 1, '/')) strlcat(up, "../", sizeof up);
	const char *prefixes[] = { "@executable_path/", "@loader_path/" };
	for (int i = 0; i < 2; ++i) {
		snprintf(path, sizeof path, "%s%susr/lib/libz.1.dylib", prefixes[i], up);
		void *lib = dlopen(path, RTLD_NOW);
		int ok = (lib != NULL) == (i == 1);
		printf("%s: %s: %s\n", ok ? "PASS" : "FAIL", prefixes[i], lib ? "loaded" : dlerror());
		failed |= !ok;
	}
	return failed;
}
