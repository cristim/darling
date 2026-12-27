// Measures how MKMapView reacts to mouse events: numbers and yes/no only.
#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
static int wheels; @interface Outer : NSView @end
@implementation Outer - (void)scrollWheel:(NSEvent *)e { wheels++; } - (BOOL)isFlipped { return YES; } @end
static int removeInDrag; static id<MKAnnotation> victim;
static MKMapView *map; static NSWindow *window; static int will, did, changing, sel, desel, seq, wa, da;
@interface D : NSObject <MKMapViewDelegate> @end
@implementation D
- (void)mapView:(MKMapView *)m regionWillChangeAnimated:(BOOL)a { will++; wa = a; }
- (void)mapView:(MKMapView *)m regionDidChangeAnimated:(BOOL)a { did++; da = a; }
- (void)mapViewDidChangeVisibleRegion:(MKMapView *)m { changing++; if (removeInDrag && changing == 3) { [m removeAnnotation:victim]; } }
- (void)mapView:(MKMapView *)m didSelectAnnotationView:(MKAnnotationView *)v { sel++; }
- (void)mapView:(MKMapView *)m didDeselectAnnotationView:(MKAnnotationView *)v { desel++; }
- (MKAnnotationView *)mapView:(MKMapView *)m viewForAnnotation:(id<MKAnnotation>)a { MKMarkerAnnotationView *v = [[MKMarkerAnnotationView alloc] initWithAnnotation:a reuseIdentifier:nil]; v.enabled = ![a.title isEqual:@"off"]; return v; }
@end
static void run(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; for (NSEvent *e; (e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES]);) [NSApp sendEvent:e]; }
static NSEvent *ev(NSEventType t, NSPoint p, int clicks) { return [NSEvent mouseEventWithType:t location:p modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil eventNumber:++seq clickCount:clicks pressure:t == NSEventTypeLeftMouseUp ? 0 : 1]; }
// Posted and not sent, because a view may track the mouse in a loop of its own.
static void post(NSEvent *e) { [NSApp postEvent:e atStart:NO]; }
static NSPoint at(double x, double y) { return [map convertPoint:NSMakePoint(x, y) toView:nil]; }
static void click(double x, double y, int n) { for (int i = 1; i <= n; i++) { post(ev(NSEventTypeLeftMouseDown, at(x, y), i)); run(0.05); post(ev(NSEventTypeLeftMouseUp, at(x, y), i)); run(0.05); } run(1.2); }
static void drag(double x, double y, double dx, double dy, double pause) { post(ev(NSEventTypeLeftMouseDown, at(x, y), 1)); run(0.05); for (int i = 1; i <= 10; i++) { post(ev(NSEventTypeLeftMouseDragged, at(x + dx * i / 10, y + dy * i / 10), 1)); run(0.03); } run(pause); post(ev(NSEventTypeLeftMouseUp, at(x + dx, y + dy), 1)); run(1.5); }
static void wheel(double x, double y, int dx, int dy, BOOL pixels) { CGEventRef c = CGEventCreateScrollWheelEvent(NULL, pixels ? kCGScrollEventUnitPixel : kCGScrollEventUnitLine, 2, dy, dx); NSPoint p = [window convertPointToScreen:at(x, y)]; CGEventSetLocation(c, CGPointMake(p.x, NSMaxY(NSScreen.screens[0].frame) - p.y)); NSEvent *e = [NSEvent eventWithCGEvent:c]; printf("  event dy %.3f scrolling %.3f precise %d phase %lu\n", e.deltaY, e.scrollingDeltaY, e.hasPreciseScrollingDeltas, (unsigned long)e.phase); [map scrollWheel:e]; CFRelease(c); run(1.5); }
static MKMapPoint c0; static double w0;
static void reset(void) { map.scrollEnabled = map.zoomEnabled = map.rotateEnabled = map.pitchEnabled = YES; [map setSelectedAnnotations:@[]]; map.camera.heading = 0; [map setRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(0, 0), MKCoordinateSpanMake(8, 12)) animated:NO]; run(0.6); c0 = MKMapPointForCoordinate(map.centerCoordinate); w0 = map.visibleMapRect.size.width; will = did = changing = sel = desel = 0; }
static void report(const char *n) { MKMapPoint c = MKMapPointForCoordinate(map.centerCoordinate); double w = map.visibleMapRect.size.width, per = w0 / map.bounds.size.width; printf("%s moved %.1f %.1f points zoom %.3f heading %.1f pitch %.1f will %d did %d changing %s selected %lu (+%d -%d) animated %d %d\n", n, (c.x - c0.x) / per, (c.y - c0.y) / per, w0 / w, map.camera.heading, map.camera.pitch, will, did, changing ? "yes" : "no", map.selectedAnnotations.count, sel, desel, wa, da); }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    map = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 600, 400)]; D *d = [D new]; map.delegate = d;
    window = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 600, 400) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; Outer *outer = [[Outer alloc] initWithFrame:NSMakeRect(0, 0, 600, 400)]; window.contentView = outer; [outer addSubview:map]; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    MKPointAnnotation *a = [MKPointAnnotation new], *b = [MKPointAnnotation new], *off = [MKPointAnnotation new]; a.coordinate = CLLocationCoordinate2DMake(0, 0); b.coordinate = CLLocationCoordinate2DMake(0, 3); off.coordinate = CLLocationCoordinate2DMake(0, -3); a.title = @"a"; b.title = @"b"; off.title = @"off"; [map addAnnotations:@[ a, b, off ]];
    run(2); reset(); NSPoint pa = NSPointFromCGPoint([map convertCoordinate:a.coordinate toPointToView:map]), pb = NSPointFromCGPoint([map convertCoordinate:b.coordinate toPointToView:map]), po = NSPointFromCGPoint([map convertCoordinate:off.coordinate toPointToView:map]);
    printf("flipped %d key %d places %.0f,%.0f %.0f,%.0f\n", map.isFlipped, window.isKeyWindow, pa.x, pa.y, pb.x, pb.y);
    printf("annotation first mouse %d marker %d\n", [[[MKAnnotationView alloc] initWithAnnotation:a reuseIdentifier:nil] acceptsFirstMouse:nil], [[map viewForAnnotation:a] acceptsFirstMouse:nil]);
    reset(); post(ev(NSEventTypeLeftMouseDown, at(pa.x, pa.y - 22), 1)); run(0.03); post(ev(NSEventTypeLeftMouseUp, at(pa.x, pa.y - 22), 1)); run(0.03); wheel(450, 300, 0, 400, YES); report("click marker, wheel at once");
    reset(); post(ev(NSEventTypeLeftMouseDown, at(pa.x, pa.y - 22), 1)); run(0.03); post(ev(NSEventTypeLeftMouseUp, at(pa.x, pa.y - 22), 1)); run(0.03); a.coordinate = CLLocationCoordinate2DMake(2, 0); run(2); report("click marker, it moves away at once"); a.coordinate = CLLocationCoordinate2DMake(0, 0);
    reset(); post(ev(NSEventTypeLeftMouseDown, at(pa.x, pa.y - 22), 1)); run(0.03); post(ev(NSEventTypeLeftMouseUp, at(pa.x, pa.y - 22), 1)); run(0.03); a.coordinate = CLLocationCoordinate2DMake(2, 0); b.coordinate = CLLocationCoordinate2DMake(0, 0); run(2); report("click marker, another comes there"); printf("is first %d second %d\n", map.selectedAnnotations.firstObject == a, map.selectedAnnotations.firstObject == b); a.coordinate = CLLocationCoordinate2DMake(0, 0); b.coordinate = CLLocationCoordinate2DMake(0, 3);
    for (int q = 0; q < 2; q++) { reset(); double x = q ? pa.x : 150, y = q ? pa.y - 22 : 300; post(ev(NSEventTypeLeftMouseDown, at(x, y), 1)); run(0.03); post(ev(NSEventTypeLeftMouseUp, at(x, y), 1)); run(0.05); post(ev(NSEventTypeLeftMouseDown, at(x, y), 2)); run(0.03); for (int i = 1; i <= 10; i++) { post(ev(NSEventTypeLeftMouseDragged, at(x + 6 * i, y + 4 * i), 2)); run(0.03); } run(0.5); post(ev(NSEventTypeLeftMouseUp, at(x + 60, y + 40), 2)); run(2); report(q ? "click marker, then drag as second" : "click empty, then drag as second"); }
    reset(); map.zoomEnabled = NO; click(pa.x, pa.y - 22, 2); run(1); report("double click on marker, no zoom");
    reset(); click(450, 300, 4); run(1.5); report("four clicks");
    reset(); wheels = 0; wheel(450, 300, 0, 1, NO); printf("outer wheels %d ", wheels); map.zoomEnabled = NO; wheel(450, 300, 0, 1, NO); printf("no zoom %d ", wheels); map.scrollEnabled = NO; wheel(450, 300, 0, 1, NO); printf("no scroll either %d ", wheels); map.zoomEnabled = YES; wheel(450, 300, 30, 0, YES); printf("sideways %d\n", wheels);
    reset(); victim = a; removeInDrag = 1; drag(pa.x, pa.y - 22, 60, 40, 0.5); run(1); report("drag from marker that is removed"); removeInDrag = 0; [map addAnnotation:a];
    reset(); [map setRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(56, 20), MKCoordinateSpanMake(4, 6)) animated:NO]; run(1); map.cameraBoundary = [[MKMapCameraBoundary alloc] initWithCoordinateRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(50, 20), MKCoordinateSpanMake(14, 20))]; run(1); c0 = MKMapPointForCoordinate(map.centerCoordinate); w0 = map.visibleMapRect.size.width; drag(150, 100, 0, 280, 0.5); run(2); printf("boundary latitude %.3f ", map.centerCoordinate.latitude); report(""); map.cameraBoundary = nil;
    reset(); post(ev(NSEventTypeLeftMouseDown, at(150, 300), 1)); run(0.05); for (int i = 1; i <= 5; i++) { post(ev(NSEventTypeLeftMouseDragged, at(150 + 6 * i, 300), 1)); run(0.03); } [map removeFromSuperview]; run(1); report("taken out of the window in a drag"); post(ev(NSEventTypeLeftMouseUp, NSMakePoint(180, 100), 1)); run(1.5); report("and the button up");
} return 0; }
