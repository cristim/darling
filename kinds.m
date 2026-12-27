#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>

static void *load(const char *name) {
	char path[256];
	snprintf(path, sizeof path, "/System/Library/PrivateFrameworks/%s.framework/%s", name, name);
	void *h = dlopen(path, RTLD_NOW);
	printf("SY load %s %d\n", name, h != NULL);
	return h;
}

static void cls(const char *fw, const char *name) {
	void *h = load(fw);
	Class c = NSClassFromString(@(name));
	printf("SY class %s found %d dlsym %d chain", name, c != nil, h && dlsym(h, [@"OBJC_CLASS_$_" stringByAppendingString:@(name)].UTF8String) != NULL);
	for (Class s = c; s; s = class_getSuperclass(s)) printf(" %s", class_getName(s));
	printf(" image %s\n", c && class_getImageName(c) ? strrchr(class_getImageName(c), '/') + 1 : "-");
}

static void str(const char *fw, const char *name) {
	void *h = load(fw);
	__unsafe_unretained id *p = h ? (__unsafe_unretained id *)dlsym(h, name) : NULL;
	BOOL is = p && [*p isKindOfClass:[NSString class]];
	printf("SY constant %s found %d string %d value %s\n", name, p != NULL, is, is ? [*p UTF8String] : "-");
}

int main(void) {
	@autoreleasepool {
		cls("FMCoreLite", "FMPreferencesUtil");
		cls("FMF", "FMFFence");
		cls("FindMyDevice", "FMDSharedConfiguration");
		cls("BluetoothManager", "BluetoothManager");
		cls("BluetoothServices", "BTAudioSession");
		cls("BackgroundTaskManagement", "BTMItem");
		cls("BackgroundTaskManagement", "BTMManager");
		cls("CloudSharing", "CSCloudSharing");
		cls("FamilyCircleUI", "FAProfilePictureStore");
		cls("CoreBluetoothUI", "CBDeviceCollectionView");
		str("CloudDocs", "BRCloudDocsErrorDomain");
		str("CoreMediaStream", "kMSASModelErrorDomain");
		void *h = load("CloudDocs");
		printf("SY function BRLoggedInUserHasManagedAppleID found %d\n", h && dlsym(h, "BRLoggedInUserHasManagedAppleID") != NULL);
	}
	return 0;
}
