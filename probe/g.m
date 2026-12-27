// g.m: our guesses for the texts (only equal or not, and lengths) and the two functions (lengths only). Never a text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
static struct { const char *name; int number; } t[] = {
	{ "HMServiceTypeAirPurifier", 0xBB },
	{ "HMServiceTypeAirQualitySensor", 0x8D },
	{ "HMServiceTypeBattery", 0x96 },
	{ "HMServiceTypeCameraControl", 0x111 },
	{ "HMServiceTypeCarbonDioxideSensor", 0x97 },
	{ "HMServiceTypeCarbonMonoxideSensor", 0x7F },
	{ "HMServiceTypeContactSensor", 0x80 },
	{ "HMServiceTypeDoorbell", 0x121 },
	{ "HMServiceTypeDoor", 0x81 },
	{ "HMServiceTypeFan", 0x40 },
	{ "HMServiceTypeFaucet", 0xD7 },
	{ "HMServiceTypeFilterMaintenance", 0xBA },
	{ "HMServiceTypeGarageDoorOpener", 0x41 },
	{ "HMServiceTypeHeaterCooler", 0xBC },
	{ "HMServiceTypeHumidifierDehumidifier", 0xBD },
	{ "HMServiceTypeHumiditySensor", 0x82 },
	{ "HMServiceTypeIrrigationSystem", 0xCF },
	{ "HMServiceTypeLeakSensor", 0x83 },
	{ "HMServiceTypeLightbulb", 0x43 },
	{ "HMServiceTypeLightSensor", 0x84 },
	{ "HMServiceTypeLockMechanism", 0x45 },
	{ "HMServiceTypeMicrophone", 0x112 },
	{ "HMServiceTypeMotionSensor", 0x85 },
	{ "HMServiceTypeOccupancySensor", 0x86 },
	{ "HMServiceTypeOutlet", 0x47 },
	{ "HMServiceTypeSecuritySystem", 0x7E },
	{ "HMServiceTypeSlats", 0xB9 },
	{ "HMServiceTypeSmokeSensor", 0x87 },
	{ "HMServiceTypeSpeaker", 0x113 },
	{ "HMServiceTypeSwitch", 0x49 },
	{ "HMServiceTypeTelevision", 0xD8 },
	{ "HMServiceTypeTemperatureSensor", 0x8A },
	{ "HMServiceTypeThermostat", 0x4A },
	{ "HMServiceTypeValve", 0xD0 },
	{ "HMServiceTypeWindowCovering", 0x8C },
	{ "HMServiceTypeWindow", 0x8B },
};
int main(int c, char **v) { @autoreleasepool { setbuf(stdout, NULL); void *m = dlopen("/System/iOSSupport/System/Library/Frameworks/HomeKit.framework/HomeKit", RTLD_NOW); if (!m) { puts("no library"); return 1; } int k = atoi(v[1]);
	if (k == 0) { for (int i = 0; i < (int)(sizeof(t) / sizeof(t[0])); i++) { id *s = dlsym(m, t[i].name); printf("%s equal %d length %lu\n", t[i].name, s && [*s isEqual:[NSString stringWithFormat:@"%08X-0000-1000-8000-0026BB765291", t[i].number]], s ? (unsigned long)[*s length] : 0); }
		id *s = dlsym(m, "HMServiceSubtypeShowerheadValve"); if (s) printf("showerhead equal %d length %lu\n", [*s isEqual:@"HMServiceSubtypeShowerheadValve"], (unsigned long)[*s length]); }
	if (k == 1 || k == 2) { NSString *(*f)(NSUInteger) = dlsym(m, k == 1 ? "HMHomeManagerDataSyncStateToString" : "HMHomeManagerStatusToString"); if (!f) return 1; for (int i = 0; i < 9; i++) { id s = f(i); printf("function %d value %d string %d length %lu\n", k, i, [s isKindOfClass:[NSString class]], (unsigned long)[s length]); } }
	if (k == 3) { id r = [[NSClassFromString(@"HMRoom") alloc] init]; printf("room %d\n", !!r); }
	if (k == 4) { id r = [[NSClassFromString(@"HMHomeManager") alloc] init]; printf("manager %d homes %d count %ld\n", !!r, [[r valueForKey:@"homes"] isKindOfClass:[NSArray class]], (long)[[r valueForKey:@"homes"] count]); [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]]; printf("later count %ld status %ld\n", (long)[[r valueForKey:@"homes"] count], (long)[[r valueForKey:@"authorizationStatus"] integerValue]); }
	return 0; } }
