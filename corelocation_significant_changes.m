// CFLAGS: -framework Foundation -framework CoreLocation
// Copyright (C) 2026 Darling developers
//
// Significant location changes: they are available, stay silent without permission (measured on macOS 26.7.3) and are
// independent of -startUpdatingLocation. In Darling the test takes the place of locationd and also checks the documented
// 500 metres and what the client asks the daemon for.
#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <xpc/xpc.h>
#if __has_include("../../src/locationd/locationd_protocol.h")
#include "../../src/locationd/locationd_protocol.h"
#define HAVE_PROTOCOL 1
#endif

static int failures;
#define CHECK(cond, name) do { \
	if (cond) printf("PASS: %s\n", name); \
	else { printf("FAIL: %s\n", name); failures++; } \
} while (0)

@interface Counter : NSObject <CLLocationManagerDelegate>
{
@public
	int updates, errors;
}
@end
@implementation Counter
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations { updates++; }
- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error { errors++; }
@end

static void spin(double seconds)
{
	NSDate *until = [NSDate dateWithTimeIntervalSinceNow: seconds];
	while ([until timeIntervalSinceNow] > 0)
		[[NSRunLoop currentRunLoop] runMode: NSDefaultRunLoopMode beforeDate: [NSDate dateWithTimeIntervalSinceNow: 0.02]];
}

#ifdef HAVE_PROTOCOL
@interface NSObject (LocationClient)
+ (id)sharedClient;
- (void)handleDaemonMessage: (xpc_object_t)message;
- (dispatch_queue_t)queue;
@end

static id client;
static xpc_connection_t toTest;
static NSMutableArray *requests; // what the client sent, as "start <accuracy> <filter>" or "stop"

static xpc_connection_t testConnection(id self, SEL _cmd)
{
	return (xpc_connection_t) xpc_retain(toTest);
}

static void replaceDaemon(void)
{
	requests = [NSMutableArray new];
	dispatch_queue_t queue = dispatch_queue_create("test.locationd", DISPATCH_QUEUE_SERIAL);
	xpc_connection_t listener = xpc_connection_create(NULL, queue);
	xpc_connection_set_event_handler(listener, ^(xpc_object_t peer) {
		if (xpc_get_type(peer) != XPC_TYPE_CONNECTION)
			return;
		xpc_retain(peer);
		xpc_connection_set_event_handler((xpc_connection_t) peer, ^(xpc_object_t message) {
			const char *op = xpc_get_type(message) == XPC_TYPE_DICTIONARY ? xpc_dictionary_get_string(message, CL_KEY_OP) : NULL;
			NSString *text = nil;
			xpc_object_t reply = op ? xpc_dictionary_create_reply(message) : NULL;
			if (reply) {
				xpc_dictionary_set_int64(reply, CL_KEY_AUTH_STATUS, kCLAuthorizationStatusDenied);
				xpc_connection_send_message((xpc_connection_t) peer, reply);
				xpc_release(reply);
			}
			if (op && !strcmp(op, CL_OP_START_UPDATING))
				text = [NSString stringWithFormat: @"start %g %g", xpc_dictionary_get_double(message, CL_KEY_DESIRED_ACCURACY),
					xpc_dictionary_get_double(message, CL_KEY_DISTANCE_FILTER)];
			else if (op && !strcmp(op, CL_OP_STOP_UPDATING))
				text = @"stop";
			if (text)
				@synchronized (requests) { [requests addObject: text]; }
		});
		xpc_connection_resume((xpc_connection_t) peer);
	});
	xpc_connection_resume(listener);
	toTest = xpc_connection_create_from_endpoint(xpc_endpoint_create(listener));
	xpc_connection_set_event_handler(toTest, ^(xpc_object_t event) {});
	xpc_connection_resume(toTest);
	Class class = NSClassFromString(@"_CLLocationClient");
	method_setImplementation(class_getInstanceMethod(class, @selector(copyConnection)), (IMP) testConnection);
	client = [class sharedClient];
}

static NSString *lastRequest(void)
{
	spin(0.3);
	@synchronized (requests) { return [[[requests lastObject] copy] autorelease]; }
}

// A location `meters` north of the starting point.
static void moveTo(double meters)
{
	xpc_object_t message = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(message, CL_KEY_OP, CL_OP_LOCATION_UPDATE);
	xpc_dictionary_set_double(message, CL_KEY_LATITUDE, 50.0 + meters / 111229.0);
	xpc_dictionary_set_double(message, CL_KEY_LONGITUDE, 14.0);
	xpc_dictionary_set_double(message, CL_KEY_HORIZONTAL_ACC, 20.0);
	[client handleDaemonMessage: message];
	xpc_release(message);
	spin(0.1);
}

static void sendDenied(void)
{
	xpc_object_t message = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(message, CL_KEY_OP, CL_OP_ERROR);
	xpc_dictionary_set_int64(message, CL_KEY_ERROR_CODE, kCLErrorDenied);
	[client handleDaemonMessage: message];
	xpc_release(message);
	spin(0.1);
}

static void testWithDaemon(void)
{
	Counter *counter = [Counter new];
	CLLocationManager *manager = [CLLocationManager new];
	manager.delegate = counter;
	manager.distanceFilter = 10;

	[manager startMonitoringSignificantLocationChanges];
	CHECK([lastRequest() isEqualToString: @"start 1000 500"], "asks for coarse locations, whatever the manager's filter is");
	moveTo(0);
	CHECK(counter->updates == 1, "the first location arrives");
	moveTo(450);
	CHECK(counter->updates == 1, "450 m are not significant");
	moveTo(550);
	CHECK(counter->updates == 2, "550 m are");
	moveTo(900);
	CHECK(counter->updates == 2, "the distance counts from the last reported location");
	sendDenied();
	CHECK(counter->errors == 0, "an error is not reported");

	[manager startUpdatingLocation];
	CHECK([lastRequest() isEqualToString: @"start -1 10"], "standard updates ask for the manager's accuracy and filter");
	moveTo(930);
	CHECK(counter->updates == 3, "standard updates use the manager's filter");
	[manager stopUpdatingLocation];
	CHECK([lastRequest() isEqualToString: @"start 1000 500"], "-stopUpdatingLocation leaves significant changes on");
	moveTo(1000);
	CHECK(counter->updates == 3, "back to significant changes only");
	moveTo(2000);
	CHECK(counter->updates == 4, "which still arrive");

	[manager stopMonitoringSignificantLocationChanges];
	CHECK([lastRequest() isEqualToString: @"stop"], "stopping tells the daemon");
	moveTo(9000);
	CHECK(counter->updates == 4, "nothing arrives after that");
	[manager startMonitoringSignificantLocationChanges];
	moveTo(2000);
	CHECK(counter->updates == 5, "a new start reports the location again");
	moveTo(2010);
	CHECK(counter->updates == 5, "but only once");
	manager.delegate = nil;
	[manager release];
	CHECK([lastRequest() isEqualToString: @"stop"], "releasing the manager stops it");
	[counter release];
}
#endif

int main(void)
{
	@autoreleasepool {
		CHECK([CLLocationManager significantLocationChangeMonitoringAvailable], "significant changes are available");
#ifdef HAVE_PROTOCOL
		replaceDaemon();
#endif
		CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
		if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted
			|| status == kCLAuthorizationStatusNotDetermined) {
			Counter *counter = [Counter new];
			CLLocationManager *manager = [CLLocationManager new];
			manager.delegate = counter;
			[manager startMonitoringSignificantLocationChanges];
			[manager startMonitoringSignificantLocationChanges];
			spin(1);
			[manager stopMonitoringSignificantLocationChanges];
			[manager stopMonitoringSignificantLocationChanges];
			CHECK(counter->errors == 0 && counter->updates == 0, "without permission nothing is reported");
			manager.delegate = nil;
			[manager release];
			[counter release];
		}
#ifdef HAVE_PROTOCOL
		testWithDaemon();
#endif
	}
	if (failures)
		printf("FAILED %d\n", failures);
	else
		printf("ALL PASSED\n");
	return failures != 0;
}
