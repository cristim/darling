// How MKMapView keeps its state and calls its delegate, through public API. Prints numbers and our own names only.
#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSMutableArray *calls;
#define SAY(...) do { printf("%s\n", [NSString stringWithFormat:__VA_ARGS__].UTF8String); fflush(stdout); } while (0)
@interface D : NSObject <MKMapViewDelegate> @property BOOL gives; @end
@implementation D
- (void)mapView:(MKMapView *)m regionWillChangeAnimated:(BOOL)a { [calls addObject:a ? @"will(a)" : @"will"]; }
- (void)mapView:(MKMapView *)m regionDidChangeAnimated:(BOOL)a { [calls addObject:a ? @"did(a)" : @"did"]; }
- (void)mapViewDidChangeVisibleRegion:(MKMapView *)m { if (![calls.lastObject isEqual:@"visible"]) [calls addObject:@"visible"]; }
- (MKAnnotationView *)mapView:(MKMapView *)m viewForAnnotation:(id<MKAnnotation>)a { [calls addObject:@"viewFor"]; if (!self.gives) return nil; MKAnnotationView *v = [[MKAnnotationView alloc] initWithAnnotation:a reuseIdentifier:@"own"]; v.frame = NSMakeRect(0, 0, 20, 10); return v; }
- (void)mapView:(MKMapView *)m didAddAnnotationViews:(NSArray *)v { [calls addObject:[NSString stringWithFormat:@"added %lu", v.count]]; }
- (void)mapView:(MKMapView *)m didSelectAnnotationView:(MKAnnotationView *)v { [calls addObject:@"select"]; }
- (void)mapView:(MKMapView *)m didDeselectAnnotationView:(MKAnnotationView *)v { [calls addObject:@"deselect"]; }
- (MKOverlayRenderer *)mapView:(MKMapView *)m rendererForOverlay:(id<MKOverlay>)o { [calls addObject:@"rendererFor"]; return [[MKPolylineRenderer alloc] initWithPolyline:(MKPolyline *)o]; }
- (void)mapView:(MKMapView *)m didAddOverlayRenderers:(NSArray *)r { [calls addObject:[NSString stringWithFormat:@"renderers %lu", r.count]]; }
@end
static NSString *R(MKCoordinateRegion r) { return [NSString stringWithFormat:@"%.4f,%.4f span %.5f,%.5f", r.center.latitude, r.center.longitude, r.span.latitudeDelta, r.span.longitudeDelta]; }
static NSString *Q(MKMapRect r) { return [NSString stringWithFormat:@"%.0f,%.0f %.0fx%.0f", r.origin.x, r.origin.y, r.size.width, r.size.height]; }
static NSString *C(MKMapCamera *c) { return [NSString stringWithFormat:@"%.4f,%.4f distance %.1f altitude %.1f pitch %.1f heading %.1f", c.centerCoordinate.latitude, c.centerCoordinate.longitude, c.centerCoordinateDistance, c.altitude, c.pitch, c.heading]; }
static void took(NSString *name) { SAY(@"  %@ calls now: %@", name, [calls componentsJoinedByString:@" "]); [calls removeAllObjects]; }
static void later(NSString *name, double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; SAY(@"  %@ calls later: %@", name, [calls componentsJoinedByString:@" "]); [calls removeAllObjects]; }
static MKPointAnnotation *P(double la, double lo) { MKPointAnnotation *p = [MKPointAnnotation new]; p.coordinate = CLLocationCoordinate2DMake(la, lo); p.title = @"abc"; return p; }
static void run(MKMapView *m, NSString *kind) {
	SAY(@"##### %@", kind); D *d = [D new]; m.delegate = d;
	SAY(@"defaults: region %@ | rect %@ | camera %@", R(m.region), Q(m.visibleMapRect), C(m.camera));
	SAY(@"defaults: zoom %d scroll %d pitch %d rotate %d compass %d scale %d zoomControls %d pitchControl %d user %d tracking %ld type %lu traffic %d buildings %d points %d filter %d boundary %d range %d config %d", m.zoomEnabled, m.scrollEnabled, m.pitchEnabled, m.rotateEnabled, m.showsCompass, m.showsScale, m.showsZoomControls, m.showsPitchControl, m.showsUserLocation, m.userTrackingMode, m.mapType, m.showsTraffic, m.showsBuildings, m.showsPointsOfInterest, m.pointOfInterestFilter != nil, m.cameraBoundary != nil, m.cameraZoomRange != nil, [m.preferredConfiguration isKindOfClass:MKStandardMapConfiguration.class]);
	SAY(@"zoom range default: %.1f %.1f same config object %d flipped %d userLocation %d", m.cameraZoomRange.minCenterCoordinateDistance, m.cameraZoomRange.maxCenterCoordinateDistance, m.preferredConfiguration == m.preferredConfiguration, m.isFlipped, m.userLocation != nil);
	took(@"defaults");
	MKCoordinateRegion a = MKCoordinateRegionMake(CLLocationCoordinate2DMake(10, 20), MKCoordinateSpanMake(2, 2));
	m.region = a; SAY(@"region 2x2: %@ | %@ | %@ | fits %@", R(m.region), Q(m.visibleMapRect), C(m.camera), R([m regionThatFits:a])); took(@"region"); later(@"region", .5);
	m.region = m.region; took(@"same region");
	m.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(60, -30), MKCoordinateSpanMake(1, 8)); SAY(@"region 1x8 at 60: %@ | %@", R(m.region), C(m.camera)); took(@"region 60");
	m.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(0, 0), MKCoordinateSpanMake(180, 360)); SAY(@"world: %@ | %@ | %@", R(m.region), Q(m.visibleMapRect), C(m.camera));
	m.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(10, 20), MKCoordinateSpanMake(1e-7, 1e-7)); SAY(@"tiny: %@ | %@", R(m.region), C(m.camera)); [calls removeAllObjects];
	@try { m.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(100, 20), MKCoordinateSpanMake(1, 1)); SAY(@"invalid center: no exception"); } @catch (NSException *e) { SAY(@"invalid center: exception, invalidArgument %d", [e.name isEqual:NSInvalidArgumentException]); }
	@try { m.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(10, 20), MKCoordinateSpanMake(-1, 1)); SAY(@"invalid span: no exception"); } @catch (NSException *e) { SAY(@"invalid span: exception, invalidArgument %d", [e.name isEqual:NSInvalidArgumentException]); }
	m.region = a; [calls removeAllObjects];
	m.centerCoordinate = CLLocationCoordinate2DMake(11, 21); SAY(@"center: %@", R(m.region)); took(@"center");
	for (NSNumber *z in @[@1000, @50000, @5000000]) { m.camera = [MKMapCamera cameraLookingAtCenterCoordinate:CLLocationCoordinate2DMake(10, 20) fromDistance:z.doubleValue pitch:0 heading:0]; SAY(@"camera %@: %@ | %@", z, C(m.camera), R(m.region)); } took(@"cameras");
	m.camera = [MKMapCamera cameraLookingAtCenterCoordinate:CLLocationCoordinate2DMake(10, 20) fromDistance:5000 pitch:30 heading:90]; SAY(@"camera turned: %@ | %@", C(m.camera), R(m.region)); [calls removeAllObjects];
	m.visibleMapRect = MKMapRectMake(1e8, 1e8, 1e6, 1e6); SAY(@"rect: %@ | %@", Q(m.visibleMapRect), C(m.camera)); took(@"rect");
	[m setVisibleMapRect:MKMapRectMake(1e8, 1e8, 1e6, 1e6) edgePadding:NSEdgeInsetsMake(10, 20, 30, 40) animated:NO]; SAY(@"rect padded: %@ | fits %@", Q(m.visibleMapRect), Q([m mapRectThatFits:MKMapRectMake(1e8, 1e8, 1e6, 1e6) edgePadding:NSEdgeInsetsMake(10, 20, 30, 40)]));
	m.region = a; NSPoint p = [m convertCoordinate:a.center toPointToView:m], q = [m convertCoordinate:CLLocationCoordinate2DMake(10.5, 20.5) toPointToView:m]; CLLocationCoordinate2D o = [m convertPoint:NSZeroPoint toCoordinateFromView:m]; NSRect rr = [m convertRegion:a toRectToView:m];
	SAY(@"convert: center %.2f,%.2f other %.2f,%.2f zero %.4f,%.4f region %.1f,%.1f %.1fx%.1f", p.x, p.y, q.x, q.y, o.latitude, o.longitude, rr.origin.x, rr.origin.y, rr.size.width, rr.size.height); later(@"before annotations", .2);
	MKPointAnnotation *one = P(10, 20), *two = P(10.5, 20.5), *far = P(-40, 100);
	[m addAnnotation:one]; SAY(@"annotation: %lu view %d", m.annotations.count, [m viewForAnnotation:one] != nil); took(@"annotation"); later(@"annotation", .5);
	MKAnnotationView *v = [m viewForAnnotation:one]; SAY(@"default view: marker %d identifier default %d", [v isKindOfClass:MKMarkerAnnotationView.class], [v.reuseIdentifier isEqual:MKMapViewDefaultAnnotationViewReuseIdentifier]);
	[m addAnnotation:one]; SAY(@"twice: %lu", m.annotations.count); d.gives = YES; [m addAnnotations:@[two, far]]; later(@"two more, one far", .5);
	SAY(@"views: two %d far %d in rect %lu", [m viewForAnnotation:two] != nil, [m viewForAnnotation:far] != nil, [m annotationsInMapRect:m.visibleMapRect].count);
	v = [m viewForAnnotation:two]; NSPoint c = [v.superview convertPoint:NSMakePoint(NSMidX(v.frame), NSMidY(v.frame)) toView:m]; p = [m convertCoordinate:two.coordinate toPointToView:m]; SAY(@"own view: center %.1f,%.1f point %.1f,%.1f", c.x, c.y, p.x, p.y);
	[m selectAnnotation:two animated:NO]; SAY(@"select: %lu isSelected %d", m.selectedAnnotations.count, v.selected); took(@"select"); later(@"select", .3);
	[m selectAnnotation:one animated:NO]; SAY(@"select another: %lu first is it %d", m.selectedAnnotations.count, m.selectedAnnotations.firstObject == one); took(@"another"); [m selectAnnotation:one animated:NO]; took(@"again");
	[m selectAnnotation:P(1, 1) animated:NO]; SAY(@"select a stranger: %lu", m.selectedAnnotations.count); took(@"stranger");
	m.selectedAnnotations = @[one, two]; SAY(@"set two: %lu", m.selectedAnnotations.count); took(@"set two"); m.selectedAnnotations = @[]; SAY(@"set none: %lu", m.selectedAnnotations.count); took(@"set none");
	[m selectAnnotation:one animated:NO]; [calls removeAllObjects]; [m removeAnnotation:one]; SAY(@"remove selected: %lu selected %lu view %d", m.annotations.count, m.selectedAnnotations.count, [m viewForAnnotation:one] != nil); took(@"remove"); [m removeAnnotation:one];
	SAY(@"dequeue own %d unknown %d", [m dequeueReusableAnnotationViewWithIdentifier:@"own"] != nil, [m dequeueReusableAnnotationViewWithIdentifier:@"none"] != nil); [m removeAnnotation:two]; SAY(@"dequeue after removal %d again %d", [m dequeueReusableAnnotationViewWithIdentifier:@"own"] == v, [m dequeueReusableAnnotationViewWithIdentifier:@"own"] != nil);
	[m registerClass:MKPinAnnotationView.class forAnnotationViewWithReuseIdentifier:@"pin"]; MKAnnotationView *pin = [m dequeueReusableAnnotationViewWithIdentifier:@"pin" forAnnotation:far]; SAY(@"registered: pin %d annotation %d", [pin isKindOfClass:MKPinAnnotationView.class], pin.annotation == far);
	CLLocationCoordinate2D cs[2] = {{10, 20}, {10.5, 20.5}}; MKPolyline *l[4]; for (int i = 0; i < 4; i++) { l[i] = [MKPolyline polylineWithCoordinates:cs count:2]; l[i].title = @(i).stringValue; }
	NSString *(^os)(void) = ^{ return [[m.overlays valueForKey:@"title"] componentsJoinedByString:@""]; };
	[calls removeAllObjects]; [m addOverlay:l[0]]; SAY(@"overlay: level road %lu labels %lu renderer %d", [m overlaysInLevel:0].count, [m overlaysInLevel:1].count, [m rendererForOverlay:l[0]] != nil); took(@"overlay"); later(@"overlay", .5);
	[m addOverlay:l[1] level:MKOverlayLevelAboveLabels]; [m addOverlay:l[2] level:MKOverlayLevelAboveRoads]; SAY(@"overlays %@", os()); [m insertOverlay:l[3] atIndex:0]; SAY(@"insert at 0: %@ labels %lu", os(), [m overlaysInLevel:1].count);
	[m removeOverlay:l[3]]; [m insertOverlay:l[3] atIndex:0 level:MKOverlayLevelAboveRoads]; SAY(@"insert at 0, roads: %@", os()); [m removeOverlay:l[3]]; [m insertOverlay:l[3] belowOverlay:l[2]]; SAY(@"below 2: %@", os()); [m insertOverlay:l[3] aboveOverlay:l[1]]; SAY(@"above 1, already there: %@", os());
	[m exchangeOverlay:l[0] withOverlay:l[1]]; SAY(@"exchange 0 1: %@ roads %lu", os(), [m overlaysInLevel:0].count); [m removeOverlays:m.overlays]; SAY(@"none: %lu", m.overlays.count);
	[calls removeAllObjects]; m.region = a; [m showAnnotations:@[P(0, 0), P(5, 5)] animated:NO]; SAY(@"show annotations: %lu %@", m.annotations.count, R(m.region)); took(@"show");
	m.mapType = MKMapTypeHybrid; SAY(@"type hybrid: hybrid %d", [m.preferredConfiguration isKindOfClass:MKHybridMapConfiguration.class]); m.preferredConfiguration = [[MKImageryMapConfiguration alloc] initWithElevationStyle:MKMapElevationStyleFlat]; SAY(@"imagery: type %lu", m.mapType); m.showsTraffic = YES; m.preferredConfiguration = [[MKStandardMapConfiguration alloc] initWithElevationStyle:MKMapElevationStyleFlat]; SAY(@"standard: type %lu traffic %d", m.mapType, m.showsTraffic); m.showsTraffic = YES; SAY(@"traffic: configuration %d", ((MKStandardMapConfiguration *)m.preferredConfiguration).showsTraffic);
	m.cameraZoomRange = [[MKMapCameraZoomRange alloc] initWithMinCenterCoordinateDistance:10000 maxCenterCoordinateDistance:20000]; SAY(@"range: %@", C(m.camera)); m.region = a; SAY(@"range, region: %@", C(m.camera)); m.cameraZoomRange = nil; SAY(@"range nil: %d", m.cameraZoomRange != nil);
	m.region = a; m.cameraBoundary = [[MKMapCameraBoundary alloc] initWithCoordinateRegion:MKCoordinateRegionMake(CLLocationCoordinate2DMake(30, 40), MKCoordinateSpanMake(1, 1))]; SAY(@"boundary: %@", R(m.region)); m.cameraBoundary = nil;
	m.region = a; [m setFrameSize:NSMakeSize(m.frame.size.width / 2, m.frame.size.height)]; [m layoutSubtreeIfNeeded]; SAY(@"half as wide: %@ | %@", R(m.region), C(m.camera)); [m removeFromSuperview]; m.delegate = nil;
}
int main(void) { @autoreleasepool {
	[NSApplication sharedApplication]; NSApp.activationPolicy = NSApplicationActivationPolicyAccessory; [NSApp finishLaunching]; calls = [NSMutableArray new];
	run([[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300)], @"no window");
	NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
	MKMapView *m = [[MKMapView alloc] initWithFrame:w.contentView.bounds]; [w.contentView addSubview:m]; [w orderFrontRegardless]; [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]]; run(m, @"window");
	MKMapView *z = [MKMapView new]; SAY(@"zero size: %@ | %@", R(z.region), Q(z.visibleMapRect)); z.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(10, 20), MKCoordinateSpanMake(2, 2)); SAY(@"zero size, set: %@", R(z.region)); z.frame = NSMakeRect(0, 0, 400, 300); [z layoutSubtreeIfNeeded]; SAY(@"zero size, then sized: %@", R(z.region));
	SAY(@"=== end"); } return 0; }
