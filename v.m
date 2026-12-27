#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
#include <stdio.h>
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); alarm(30); @autoreleasepool { [NSApplication sharedApplication]; Class c = NSClassFromString(@"MKPitchButton");
	for (NSString *s in @[ @"pitchButtonWithMapView:" ]) printf("Y1 class answers %s %d\n", s.UTF8String, [c respondsToSelector:NSSelectorFromString(s)]);
	for (NSString *s in @[ @"mapView", @"setMapView:", @"visibility", @"setVisibility:" ]) printf("Y1 instance answers %s %d\n", s.UTF8String, [c instancesRespondToSelector:NSSelectorFromString(s)]);
	MKMapView *map = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200)];
	NSView *v = [c respondsToSelector:NSSelectorFromString(@"pitchButtonWithMapView:")] ? [c performSelector:NSSelectorFromString(@"pitchButtonWithMapView:") withObject:map] : [[c alloc] initWithFrame:NSZeroRect];
	NSSize i = v.intrinsicContentSize; NSSize f = v.fittingSize; printf("Y1 frame %s intrinsic %g %g fitting %g %g hidden %d alpha %g\n", NSStringFromRect(v.frame).UTF8String, i.width, i.height, f.width, f.height, v.hidden, v.alphaValue);
	if ([v respondsToSelector:NSSelectorFromString(@"visibility")]) printf("Y1 visibility %ld map %d\n", (long)[[v valueForKey:@"visibility"] integerValue], [v valueForKey:@"mapView"] == map);
	} return 0; }
