#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
#import <objc/runtime.h>
#include <stdio.h>
@interface Map : MKMapView
@end
static int gone; @implementation Map
- (void)dealloc { gone++; [super dealloc]; }
@end
@interface NSView (P)
+ (instancetype)pitchButtonWithMapView:(id)m; + (instancetype)zoomControlWithMapView:(id)m;
@property (nonatomic, weak) id mapView;
@end
static void run(const char *name, int mode, int wait) { gone = 0; NSView *b = nil; Map *map; NSUInteger c0 = 0, c1 = 0;
	@autoreleasepool { map = [[Map alloc] initWithFrame:NSMakeRect(0, 0, 300, 200)]; c0 = [map retainCount];
		if (mode == 1) b = [[NSClassFromString(@"MKPitchButton") pitchButtonWithMapView:map] retain]; if (mode == 2) b = [[MKZoomControl zoomControlWithMapView:map] retain];
		if (mode == 3) { b = [[NSClassFromString(@"MKPitchButton") alloc] initWithFrame:NSZeroRect]; b.mapView = map; }
		if (mode == 4) { b = [[NSClassFromString(@"MKPitchButton") pitchButtonWithMapView:map] retain]; b.mapView = nil; }
		c1 = [map retainCount]; }
	NSUInteger c2 = [map retainCount]; [map release]; int before = gone;
	if (wait) @autoreleasepool { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]]; }
	int after = gone; [b release]; if (wait) @autoreleasepool { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:2]]; }
	printf("Y4 %s: count new %lu with button %lu after pool %lu; gone at once %d, after waiting %d, after the button's release %d\n", name, c0, c1, c2, before, after, gone); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); alarm(90); @autoreleasepool { [NSApplication sharedApplication]; }
	run("map alone", 0, 0); run("map alone, wait", 0, 1); run("pitch", 1, 0); run("pitch, wait", 1, 1); run("zoom", 2, 0); run("zoom, wait", 2, 1); run("pitch by init", 3, 1); run("pitch then nil", 4, 1); return 0; }
