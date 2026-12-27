// Measures how MKMapView reacts to mouse events: numbers and yes/no only.
#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
static MKMapView *map; static NSWindow *window; static int will, did, changing, sel, desel, seq, wa, da;
@interface D : NSObject <MKMapViewDelegate> @end
@implementation D
- (void)mapView:(MKMapView *)m regionWillChangeAnimated:(BOOL)a { will++; wa = a; }
- (void)mapView:(MKMapView *)m regionDidChangeAnimated:(BOOL)a { did++; da = a; }
- (void)mapViewDidChangeVisibleRegion:(MKMapView *)m { changing++; }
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
    window = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 600, 400) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; window.contentView = map; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    MKPointAnnotation *a = [MKPointAnnotation new], *b = [MKPointAnnotation new], *off = [MKPointAnnotation new]; a.coordinate = CLLocationCoordinate2DMake(0, 0); b.coordinate = CLLocationCoordinate2DMake(0, 3); off.coordinate = CLLocationCoordinate2DMake(0, -3); a.title = @"a"; b.title = @"b"; off.title = @"off"; [map addAnnotations:@[ a, b, off ]];
    run(2); reset(); NSPoint pa = NSPointFromCGPoint([map convertCoordinate:a.coordinate toPointToView:map]), pb = NSPointFromCGPoint([map convertCoordinate:b.coordinate toPointToView:map]), po = NSPointFromCGPoint([map convertCoordinate:off.coordinate toPointToView:map]);
    printf("flipped %d key %d places %.0f,%.0f %.0f,%.0f\n", map.isFlipped, window.isKeyWindow, pa.x, pa.y, pb.x, pb.y);
    printf("first responder %d first mouse %d\n", map.acceptsFirstResponder, [map acceptsFirstMouse:ev(NSEventTypeLeftMouseDown, at(450, 300), 1)]);
    reset(); post(ev(NSEventTypeLeftMouseDown, at(pa.x, pa.y - 22), 1)); run(0.6); report("marker, button down"); post(ev(NSEventTypeLeftMouseUp, at(pa.x, pa.y - 22), 1)); run(0.6); report("marker, button up");
    [map setSelectedAnnotations:@[ a ]]; run(0.3); post(ev(NSEventTypeLeftMouseDown, at(100, 350), 1)); run(0.6); report("empty, button down"); post(ev(NSEventTypeLeftMouseUp, at(100, 350), 1)); run(0.6); report("empty, button up");
    reset(); post(ev(NSEventTypeLeftMouseDown, at(150, 300), 1)); run(0.1); post(ev(NSEventTypeLeftMouseDragged, at(180, 320), 1)); run(0.3); report("drag, half way"); post(ev(NSEventTypeLeftMouseDragged, at(210, 340), 1)); run(0.5); post(ev(NSEventTypeLeftMouseUp, at(210, 340), 1)); run(0.3); report("drag, 0.3 s after the end"); run(3); report("drag, 3 s later");
    reset(); map.scrollEnabled = NO; click(450, 300, 2); run(1); report("double click, no scroll");
    reset(); click(pa.x, pa.y - 22, 2); run(1); report("double click on marker");
    reset(); post([NSEvent mouseEventWithType:NSEventTypeLeftMouseDown location:at(450, 300) modifierFlags:NSEventModifierFlagOption timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil eventNumber:++seq clickCount:1 pressure:1]); run(0.05); post(ev(NSEventTypeLeftMouseUp, at(450, 300), 1)); run(1); report("option click");
    unichar keys[] = { NSUpArrowFunctionKey, NSLeftArrowFunctionKey, '+', '-', '=' }; [window makeFirstResponder:map];
    for (int i = 0; i < 5; i++) { reset(); NSString *k = [NSString stringWithCharacters:&keys[i] length:1]; for (int t = 0; t < 2; t++) { post([NSEvent keyEventWithType:t ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil characters:k charactersIgnoringModifiers:k isARepeat:NO keyCode:0]); run(0.2); } run(1); printf("key %d ", i); report(""); }
    for (int i = 0; i < 3; i++) { reset(); [map setRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(60, 20), MKCoordinateSpanMake(10, 30)) animated:NO]; run(1); c0 = MKMapPointForCoordinate(map.centerCoordinate); w0 = map.visibleMapRect.size.width; double dist = map.camera.centerCoordinateDistance; if (i == 0) drag(150, 100, 0, 250, 0.5); else if (i == 1) wheel(300, 380, 0, 400, YES); else click(300, 380, 2); run(1); printf("north %d distance %.4f ", i, map.camera.centerCoordinateDistance / dist); report(""); }
    reset(); map.camera.heading = 90; run(1); c0 = MKMapPointForCoordinate(map.centerCoordinate); double tall = map.visibleMapRect.size.height; w0 = tall; drag(150, 300, 60, 40, 0.5); MKMapPoint c = MKMapPointForCoordinate(map.centerCoordinate); printf("turned moved %.1f %.1f\n", (c.x - c0.x) / (tall / 600), (c.y - c0.y) / (tall / 600));
} return 0; }
