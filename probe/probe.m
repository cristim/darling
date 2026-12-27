// Measures how MKMapView reacts to mouse events: numbers and yes/no only.
#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
static MKMapView *map; static NSWindow *window; static int will, did, changing, sel, desel, seq;
@interface D : NSObject <MKMapViewDelegate> @end
@implementation D
- (void)mapView:(MKMapView *)m regionWillChangeAnimated:(BOOL)a { will++; }
- (void)mapView:(MKMapView *)m regionDidChangeAnimated:(BOOL)a { did++; }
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
static void wheel(double x, double y, int dx, int dy, BOOL pixels) { CGEventRef c = CGEventCreateScrollWheelEvent(NULL, pixels ? kCGScrollEventUnitPixel : kCGScrollEventUnitLine, 2, dy, dx); NSPoint p = [window convertPointToScreen:at(x, y)]; CGEventSetLocation(c, CGPointMake(p.x, NSMaxY(NSScreen.screens[0].frame) - p.y)); NSEvent *e = [NSEvent eventWithCGEvent:c]; [map scrollWheel:e]; CFRelease(c); run(1.5); }
static MKMapPoint c0; static double w0;
static void reset(void) { map.scrollEnabled = map.zoomEnabled = map.rotateEnabled = map.pitchEnabled = YES; [map setSelectedAnnotations:@[]]; map.camera.heading = 0; [map setRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(0, 0), MKCoordinateSpanMake(8, 12)) animated:NO]; run(0.6); c0 = MKMapPointForCoordinate(map.centerCoordinate); w0 = map.visibleMapRect.size.width; will = did = changing = sel = desel = 0; }
static void report(const char *n) { MKMapPoint c = MKMapPointForCoordinate(map.centerCoordinate); double w = map.visibleMapRect.size.width, per = w0 / map.bounds.size.width; printf("%s moved %.1f %.1f points zoom %.3f heading %.1f pitch %.1f will %d did %d changing %s selected %lu (+%d -%d)\n", n, (c.x - c0.x) / per, (c.y - c0.y) / per, w0 / w, map.camera.heading, map.camera.pitch, will, did, changing ? "yes" : "no", map.selectedAnnotations.count, sel, desel); }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    map = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 600, 400)]; D *d = [D new]; map.delegate = d;
    window = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 600, 400) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; window.contentView = map; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    MKPointAnnotation *a = [MKPointAnnotation new], *b = [MKPointAnnotation new], *off = [MKPointAnnotation new]; a.coordinate = CLLocationCoordinate2DMake(0, 0); b.coordinate = CLLocationCoordinate2DMake(0, 3); off.coordinate = CLLocationCoordinate2DMake(0, -3); a.title = @"a"; b.title = @"b"; off.title = @"off"; [map addAnnotations:@[ a, b, off ]];
    run(2); reset(); NSPoint pa = NSPointFromCGPoint([map convertCoordinate:a.coordinate toPointToView:map]), pb = NSPointFromCGPoint([map convertCoordinate:b.coordinate toPointToView:map]), po = NSPointFromCGPoint([map convertCoordinate:off.coordinate toPointToView:map]);
    printf("flipped %d key %d places %.0f,%.0f %.0f,%.0f\n", map.isFlipped, window.isKeyWindow, pa.x, pa.y, pb.x, pb.y);
    reset(); click(pa.x, pa.y - 22, 1); report("click marker"); click(pa.x, pa.y - 22, 1); report("click it again"); click(pb.x, pb.y - 22, 1); report("click other"); click(100, 350, 1); report("click empty");
    reset(); click(po.x, po.y - 22, 1); report("click disabled");
    reset(); [map selectAnnotation:a animated:NO]; click(po.x, po.y - 22, 1); report("click disabled with selection");
    reset(); drag(150, 300, 60, 40, 0.4); report("drag"); reset(); drag(150, 300, 60, 40, 0); report("drag and release at once"); reset(); drag(150, 300, 2, 1, 0.4); report("drag 2 points");
    reset(); drag(pa.x, pa.y - 22, 60, 40, 0.4); report("drag from marker");
    reset(); [map selectAnnotation:a animated:NO]; run(0.5); drag(150, 300, 60, 40, 0.4); report("drag with selection");
    reset(); map.scrollEnabled = NO; drag(150, 300, 60, 40, 0.4); report("drag, no scroll");
    reset(); click(450, 300, 2); report("double click"); reset(); map.zoomEnabled = NO; click(450, 300, 2); report("double click, no zoom");
    reset(); wheel(450, 300, 0, 40, YES); report("wheel pixels up 40"); reset(); wheel(450, 300, 30, 0, YES); report("wheel pixels right 30"); reset(); wheel(450, 300, 0, 1, NO); report("wheel line up 1"); reset(); wheel(450, 300, 0, -1, NO); report("wheel line down 1"); reset(); wheel(450, 300, 0, 3, NO); report("wheel line up 3");
    reset(); map.zoomEnabled = NO; wheel(450, 300, 0, 1, NO); report("wheel line, no zoom"); reset(); map.scrollEnabled = NO; wheel(450, 300, 0, 1, NO); report("wheel line, no scroll"); reset(); map.scrollEnabled = NO; wheel(450, 300, 0, 40, YES); report("wheel pixels, no scroll");
} return 0; }
