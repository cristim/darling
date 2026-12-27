// Calls C functions of GeoServices whose names say what they take. Every case runs in its own process.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { double a, b; } P2; typedef struct { double a, b, c; } P3; typedef struct { double a, b, c, d; } P4;
static void *lib;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(lib, name))
static void run(const char *what, void (^block)(void)) {
	fflush(stdout); pid_t p = fork();
	if (!p) { alarm(5); printf("%s = ", what); @autoreleasepool { block(); } puts(""); fflush(stdout); _exit(0); }
	int s = 0; waitpid(p, &s, 0); if (s) printf("%s CRASH %d\n", what, s);
}
static void obj(id o) { printf("%s <%s>", o ? [[o description] UTF8String] : "nil", o ? class_getName(object_getClass(o)) : "-"); }
#define R(...) run([NSString stringWithFormat:__VA_ARGS__].UTF8String, ^
int main(void) {
	setvbuf(stdout, NULL, _IOFBF, 1 << 16); lib = dlopen("/System/Library/PrivateFrameworks/MapsSupport.framework/MapsSupport", RTLD_NOW);
	printf("lib %d\n", lib != NULL); void (^say)(id) = ^(id o) { printf("%s ", o ? class_getName(object_getClass(o)) : "nil"); if (o) printf("%s", [[[o description] stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"] UTF8String]); };
	static void *vg; vg = dlopen("/System/Library/PrivateFrameworks/VirtualGarage.framework/VirtualGarage", RTLD_NOW); printf("vg %d\n", vg != NULL);
	#define V(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(vg, name))
	R(@"MSPBundle") { say(F(id, "MSPBundle", void)()); });
	R(@"receivingAvailable") { printf("%d", F(BOOL, "MSPSharedTripReceivingAvailable", void)()); });
	R(@"sharingAvailable") { printf("%d", F(BOOL, "MSPSharedTripSharingAvailable", void)()); });
	for (int i = -1; i < 9; i++) { R(@"detailView(%d)", i) { printf("%d", F(BOOL, "MSPSharedTripReceiverDetailViewSupportedForTransportType", long)(i)); }); R(@"sharingSupported(%d)", i) { printf("%d", F(BOOL, "MSPSharedTripSharingSupportedForTransportType", long)(i)); }); }
	NSArray *raw = @[@"SMS", @"RCS", @"iMessage", @"iMessageLite", @"Maps", @"sms", @"", @"x", @"com.apple.madrid", @"com.apple.private.alloy.maps.eta", @"SatelliteSMS"];
	for (NSString *r in raw) R(@"serviceName(%@)", r) { say(F(id, "MSPSharedTripServiceNameForRawServiceName", id)(r)); });
	R(@"serviceName(nil)") { say(F(id, "MSPSharedTripServiceNameForRawServiceName", id)(nil)); });
	R(@"getStorage(nil)") { say(F(id, "MSPHistoryEntryGetStorage", id)(nil)); });
	R(@"makeFromStorage(nil)") { say(F(id, "MSPHistoryEntryMakeFromStorage", id)(nil)); });
	R(@"IsEVRoutingSupported") { printf("%d", V(BOOL, "IsEVRoutingSupported", void)()); });
	R(@"optionsList()") { say(V(id, "VGChargingConnectorTypeOptionsList", void)()); });
	for (int i = 0; i < 12; i++) { long v = i < 10 ? 1L << i : i == 10 ? 0 : 3; R(@"geoType(%ld)", v) { printf("%d", V(int, "GEOEvChargingConnectorTypeFromVGConnectorType", long)(v)); }); R(@"unpacked(%ld)", v) { say(V(id, "VGChargingConnectorTypeOptionsUnpacked", long)(v)); }); }
	for (int i = 5; i < 12; i++) R(@"geoType(%d)", i) { printf("%d", V(int, "GEOEvChargingConnectorTypeFromVGConnectorType", long)(i)); });
	R(@"unpacked(255)") { say(V(id, "VGChargingConnectorTypeOptionsUnpacked", long)(255)); }); R(@"unpacked(-1)") { say(V(id, "VGChargingConnectorTypeOptionsUnpacked", long)(-1)); });
	NSArray *lists = @[@[], @[@1], @[@1, @2], @[@2, @4], @[@1, @1], @[@8, @3], @[@1024]];
	for (NSArray *l in lists) R(@"packed(%@)", [l componentsJoinedByString:@","]) { printf("%ld", V(long, "VGChargingConnectorTypeOptionsPacked", id)(l)); });
	R(@"packed(set 1,2)") { printf("%ld", V(long, "VGChargingConnectorTypeOptionsPacked", id)([NSSet setWithObjects:@1, @2, nil])); });
	R(@"packed(nil)") { printf("%ld", V(long, "VGChargingConnectorTypeOptionsPacked", id)(nil)); });
	R(@"networkStorage(nil)") { say(V(id, "VGChargingNetworkStorageFromVGChargingNetwork", id)(nil)); });
	R(@"stopHosting") { V(void, "stopHostingVirtualGarageService", void)(); printf("returned"); });
	puts("all done"); return 0;
}
