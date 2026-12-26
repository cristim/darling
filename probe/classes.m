#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>

static void describe(const char *name)
{
	Class c = objc_getClass(name);
	if (!c) { printf("%s: absent\n", name); return; }
	printf("%s: superclass %s, NSCopying %d, NSCoding %d, NSSecureCoding %d\n", name, class_getName(class_getSuperclass(c)),
	    [c conformsToProtocol:@protocol(NSCopying)], [c conformsToProtocol:@protocol(NSCoding)],
	    [c conformsToProtocol:@protocol(NSSecureCoding)]);
}

int main(void)
{
	@autoreleasepool {
		void *dc = dlopen("/System/Library/PrivateFrameworks/DocumentCamera.framework/DocumentCamera", RTLD_NOW);
		printf("DocumentCamera %s\n", dc ? "loaded" : dlerror());
		void *pk = dlopen("/System/Library/Frameworks/PencilKit.framework/PencilKit", RTLD_NOW);
		printf("PencilKit %s\n", pk ? "loaded" : dlerror());
		describe("ICDocCamImageFilters");
		describe("ICDocCamImageQuad");
		describe("PKMetalUtility");
		const char *names[] = { "dc_clockwiseRotationsFromUpToMatchOrientation", "dc_orientationByRotatingLeft", "dc_orientationByRotatingRight" };
		for (int i = 0; i < 3; i++) {
			long (*f)(long) = dlsym(dc ?: RTLD_DEFAULT, names[i]);
			printf("%s:", names[i]);
			if (!f) { printf(" absent\n"); continue; }
			for (long v = -1; v < 11; v++) printf(" %ld->%ld", v, f(v));
			printf("\n");
			fflush(stdout);
		}
	}
	return 0;
}
