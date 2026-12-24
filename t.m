#import <Foundation/Foundation.h>
#import <CoreWLAN/CoreWLAN.h>
#include <stdio.h>
static const char *kind(id o) { return o == nil ? "nil" : [NSStringFromClass([o class]) UTF8String]; }
int main(void) {
	@autoreleasepool {
		CWWiFiClient *c = [CWWiFiClient sharedWiFiClient];
		printf("shared: %s, same object again: %d\n", kind(c), c == [CWWiFiClient sharedWiFiClient]);
		CWWiFiClient *own = [[CWWiFiClient alloc] init];
		printf("alloc init: %s, the shared one: %d\n", kind(own), own == c);
		NSArray *names = [CWWiFiClient interfaceNames];
		printf("interfaceNames: array %d nil %d count %lu\n", [names isKindOfClass:[NSArray class]], names == nil, (unsigned long)[names count]);
		NSArray *all = [c interfaces];
		printf("interfaces: array %d nil %d count %lu\n", [all isKindOfClass:[NSArray class]], all == nil, (unsigned long)[all count]);
		CWInterface *d = [c interface];
		printf("interface: %s, has a name %d\n", kind(d), [d interfaceName] != nil);
		CWInterface *n = [c interfaceWithName:nil];
		printf("interfaceWithName:nil: %s, has a name %d\n", kind(n), [n interfaceName] != nil);
		for (NSString *name in @[ @"nosuch9", @"lo0", @"en0", @"" ]) {
			CWInterface *i = [c interfaceWithName:name];
			printf("interfaceWithName:\"%s\": %s, name kept %d, powerOn %d, ssid nil %d\n", [name UTF8String], kind(i), [[i interfaceName] isEqual:name], [i powerOn], [i ssid] == nil);
		}
	}
	return 0;
}
