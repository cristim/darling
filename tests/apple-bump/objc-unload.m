// CFLAGS: -O1 -fno-objc-arc -framework Foundation
// dlclose() of bundles with Objective-C classes: the runtime forgets their classes, and finds them again after a new
// dlopen(). Uses the preference panes, which System Preferences loads in the same way.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

static int failures;

static void expect(BOOL ok, const char *pane, const char *what)
{
	if (!ok)
		printf("FAIL: %s: %s\n", pane, what);
	failures += !ok;
}

static void useClasses(const char *pane, char (*names)[128], unsigned count)
{
	for (unsigned i = 0; i < count; i++) {
		Class c = objc_getClass(names[i]);
		expect(c != Nil, pane, "class found while loaded");
		// runs +initialize, fills the caches and attaches a side table entry and an associated object
		id object = class_createInstance(c, 0);
		expect([object isKindOfClass:[NSObject class]] && [object hash] != 0, pane, "message to an instance");
		objc_setAssociatedObject(object, names, @"value", OBJC_ASSOCIATION_RETAIN);
		expect([objc_getAssociatedObject(object, names) isEqual:@"value"], pane, "associated object");
		object_dispose(object);
	}
}

int main(void)
{
	@autoreleasepool {
		const char *panes[] = { "Darling", "DateTime", "General", "Keyboard", "Localization" };
		int tested = 0;
		for (int p = 0; p < 5; p++) {
			NSString *directory = [NSString stringWithFormat:@"/System/Library/PreferencePanes/%s.prefPane", panes[p]];
			const char *path = [[[NSBundle bundleWithPath:directory] executablePath] fileSystemRepresentation];
			if (path == NULL)
				continue;
			static char names[64][128];
			unsigned count = 0;
			for (int round = 0; round < 25; round++) {
				void *handle = dlopen(path, RTLD_NOW | RTLD_LOCAL);
				if (handle == NULL) {
					printf("FAIL: %s: %s\n", panes[p], dlerror());
					failures++;
					break;
				}
				if (round == 0) {
					unsigned n = 0;
					// the runtime's name for the image can differ from ours by links in the path
					void *principal = NULL;
					const char **images = objc_copyImageNames(&n);
					for (unsigned i = 0; i < n; i++) {
						if (strstr(images[i], [directory lastPathComponent].UTF8String))
							principal = (void *)images[i];
					}
					expect(principal != NULL, panes[p], "image known to the runtime");
					const char **own = principal ? objc_copyClassNamesForImage(principal, &count) : NULL;
					count = count > 64 ? 64 : count;
					for (unsigned i = 0; i < count; i++)
						strlcpy(names[i], own[i], sizeof(names[i]));
					free(own);
					free(images);
					expect(count > 0, panes[p], "has classes");
				}
				useClasses(panes[p], names, count);
				dlclose(handle);
				if (dlopen(path, RTLD_NOLOAD) != NULL) {
					expect(NO, panes[p], "unloaded by dlclose");
					break;
				}
				for (unsigned i = 0; i < count; i++)
					expect(objc_lookUpClass(names[i]) == Nil, panes[p], "class forgotten after dlclose");
			}
			tested++;
			printf("%s: %u classes\n", panes[p], count);
		}
		expect(tested > 0, "panes", "at least one is installed");
	}
	printf("RESULT %s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
