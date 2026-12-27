#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
int main(void)
{
	@autoreleasepool {
		static const char *libs[] = { "MapsSupport", "VirtualGarage", "GeoAnalytics", "SAObjects", "PeopleSuggester", "CoreRoutine" };
		for (int i = 0; i < 6; i++) if (!dlopen([NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%s.framework/%s", libs[i], libs[i]].UTF8String, RTLD_NOW)) puts(dlerror());
		for (NSString *n in @[@"GEOAPSharedStateData", @"SALocalSearchBusiness2", @"SALocalSearchMapItemList", @"SALocation", @"_PSMapsFeedbackAction", @"VGChargingNetworkStorage", @"VGChargingNetworksStorage", @"MSPPinStorage", @"MSPMutableHistoryEntry", @"GEOAPPortal"]) {
			for (Class c = NSClassFromString(n); c; c = class_getSuperclass(c)) printf("%s(%s) ", class_getName(c), [NSString stringWithUTF8String:class_getImageName(c) ?: ""].lastPathComponent.UTF8String);
			puts("");
		}
		void *vg = dlopen("/System/Library/PrivateFrameworks/VirtualGarage.framework/VirtualGarage", RTLD_NOW);
		id (*list)(void) = dlsym(vg, "VGChargingConnectorTypeOptionsList"), (*unpack)(long) = dlsym(vg, "VGChargingConnectorTypeOptionsUnpacked"), (*store)(id) = dlsym(vg, "VGChargingNetworkStorageFromVGChargingNetwork");
		id o, u, s; @autoreleasepool { o = [list() retain]; u = [unpack(3) retain]; s = [store(nil) retain]; printf("list same %d ", o == list()); }
		printf("after pool: unpacked %lu storage %lu\n", (unsigned long)[u retainCount], (unsigned long)[s retainCount]);
		puts("all done");
	}
	return 0;
}
