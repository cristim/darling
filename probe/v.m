#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
#import <objc/message.h>
static void run(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
@interface FixedPin : NSObject <MKAnnotation> { @public CLLocationCoordinate2D c; } @end
@implementation FixedPin - (CLLocationCoordinate2D)coordinate { return c; } @end
static FixedPin *pin(double a, double b) { FixedPin *p = [FixedPin new]; p->c = CLLocationCoordinate2DMake(a, b); return p; }
@interface Del : NSObject <MKMapViewDelegate> { @public int mode; int views, added, sel, desel; __unsafe_unretained id other; } @end
@implementation Del
- (MKAnnotationView *)mapView:(MKMapView *)m viewForAnnotation:(id<MKAnnotation>)a { views++; return [[MKPinAnnotationView alloc] initWithAnnotation:a reuseIdentifier:@"p"]; }
- (void)mapView:(MKMapView *)m didAddAnnotationViews:(NSArray *)v { added += v.count; }
- (void)mapView:(MKMapView *)m didSelectAnnotationView:(MKAnnotationView *)v { sel++; }
- (void)mapView:(MKMapView *)m didDeselectAnnotationView:(MKAnnotationView *)v { desel++;
  if (mode == 1) printf(" in didDeselect: has it %d;", [m.annotations containsObject:v.annotation]);
  if (mode == 2) [m removeAnnotation:v.annotation];
  if (mode == 3 && other) { id o = other; other = nil; [m selectAnnotation:o animated:NO]; } }
@end
static NSWindow *W; 
static MKMapView *map(double w, double h) { MKMapView *m = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, w, h)]; [W.contentView addSubview:m]; run(0.3); return m; }
static void show(const char *n, MKMapView *m) { MKCoordinateRegion r = m.region; MKMapRect v = m.visibleMapRect; printf("%s: %.4f,%.4f span %.4f,%.4f rect %.0f,%.0f %.0fx%.0f distance %.0f\n", n, r.center.latitude, r.center.longitude, r.span.latitudeDelta, r.span.longitudeDelta, v.origin.x, v.origin.y, v.size.width, v.size.height, m.camera.centerCoordinateDistance); }
static const char *raises(void (^b)(void)) { @try { b(); return "no"; } @catch (NSException *e) { return "yes"; } }
#define REG(a,b,c,d) MKCoordinateRegionMake(CLLocationCoordinate2DMake(a,b), MKCoordinateSpanMake(c,d))
int main(void) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; W = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,1000,800) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [W orderFrontRegardless];
  double sizes[][2] = {{400,300},{1000,300},{1400,300},{1400,900},{300,1200},{2400,1500}};
  for (int i = 0; i < 6; i++) { MKMapView *m = map(sizes[i][0], sizes[i][1]); char n[64]; snprintf(n, 64, "%.0fx%.0f world", sizes[i][0], sizes[i][1]); [m setVisibleMapRect:MKMapRectWorld]; run(0.2); show(n, m); printf("  again raises %s\n", raises(^{ m.region = m.region; }));
    m.camera = [MKMapCamera cameraLookingAtCenterCoordinate:CLLocationCoordinate2DMake(10,20) fromDistance:1e9 pitch:0 heading:45]; run(0.2); show("  far, heading 45", m); [m removeFromSuperview]; }
  MKMapView *m = map(400, 300);
  double spans[][2] = {{179,10},{181,10},{10,359},{10,361},{181,361},{200,400}};
  for (int i = 0; i < 6; i++) { double a = spans[i][0], b = spans[i][1]; printf("span %.0f,%.0f raises %s\n", a, b, raises(^{ m.region = REG(0,0,a,b); })); }
  printf("fits raises %s\n", raises(^{ [m regionThatFits:REG(0,0,200,400)]; }));
  // resizing and collapsing
  m.region = REG(10,20,2,2); run(0.2); show("400x300", m); [m setFrameSize:NSMakeSize(400,600)]; run(0.3); show("400x600", m); [m setFrameSize:NSMakeSize(400,300)]; run(0.3); show("back", m);
  m.cameraZoomRange = [[MKMapCameraZoomRange alloc] initWithMaxCenterCoordinateDistance:20000]; run(0.2); show("max 20000", m); [m setFrameSize:NSMakeSize(400,600)]; run(0.3); show("max 20000, 400x600", m); m.cameraZoomRange = nil; [m setFrameSize:NSMakeSize(400,300)];
  m.region = REG(10,20,2,2); run(0.2); [m setFrameSize:NSMakeSize(400,0)]; run(0.2); show("collapsed", m); m.region = REG(30,40,2,2); run(0.2); show("collapsed, set", m); [m setFrameSize:NSMakeSize(400,300)]; run(0.3); show("opened", m); [m removeFromSuperview];
  // antimeridian
  m = map(400,300); Del *d = [Del new]; m.delegate = d; m.region = REG(0,179,4,4); run(0.3); show("at 179", m); FixedPin *p = pin(0,-179); [m addAnnotation:p]; run(0.5); MKAnnotationView *v = [m viewForAnnotation:p]; printf("pin across: view %d x %.0f\n", v != nil, v ? NSMidX(v.frame) : -1);
  NSRect r = [m convertRegion:REG(0,180,2,2) toRectToView:m]; printf("region across: %.0f,%.0f %.0fx%.0f\n", r.origin.x, r.origin.y, r.size.width, r.size.height);
  printf("in rect across: %lu\n", (unsigned long)[m annotationsInMapRect:m.visibleMapRect].count);
  m.region = REG(0,0,100,100); run(0.2); r = [m convertRegion:REG(0,100,20,200) toRectToView:m]; printf("wide region: %.0f..%.0f\n", NSMinX(r), NSMaxX(r));
  m.cameraBoundary = [[MKMapCameraBoundary alloc] initWithCoordinateRegion:REG(0,179.5,2,2)]; m.region = REG(0,-179.8,0.5,0.5); run(0.3); show("boundary across, inside", m); m.region = REG(0,-170,0.5,0.5); run(0.3); show("boundary across, outside", m); m.cameraBoundary = nil; [m removeFromSuperview];
  // selection
  m = map(400,300); d = [Del new]; m.delegate = d; m.region = REG(10,20,2,2); FixedPin *a = pin(10,20), *b = pin(10.2,20), *c = pin(9.8,20); [m addAnnotations:@[a,b,c]]; run(0.4); d->mode = 1; [m selectAnnotation:a animated:NO]; [m removeAnnotation:a]; run(0.2); printf(" sel %d desel %d left %lu selected %lu\n", d->sel, d->desel, m.annotations.count, m.selectedAnnotations.count);
  d->mode = 2; [m selectAnnotation:b animated:NO]; printf("remove in didDeselect raises %s", raises(^{ [m removeAnnotation:b]; })); run(0.2); printf(" left %lu\n", m.annotations.count);
  d->mode = 0; FixedPin *e = pin(10,20), *f = pin(10.1,20); [m addAnnotations:@[e,f]]; run(0.3); [m selectAnnotation:e animated:NO]; d->mode = 3; d->other = c; [m selectAnnotation:f animated:NO]; run(0.2); id s = m.selectedAnnotations.firstObject; printf("select in didDeselect: selected %lu is %s; views selected e%d f%d c%d\n", m.selectedAnnotations.count, s == f ? "asked" : s == c ? "delegate's" : "other", [m viewForAnnotation:e].selected, [m viewForAnnotation:f].selected, [m viewForAnnotation:c].selected);
  d->mode = 0; FixedPin *far = pin(50,100); [m addAnnotation:far]; run(0.2); d->sel = d->desel = 0; [m selectAnnotation:far animated:NO]; run(0.2); printf("off screen: selected %lu view %d sel %d", m.selectedAnnotations.count, [m viewForAnnotation:far] != nil, d->sel); m.region = REG(50,100,2,2); run(0.5); printf("; then view %d selected %d sel %d", [m viewForAnnotation:far] != nil, [m viewForAnnotation:far].selected, d->sel); [m deselectAnnotation:far animated:NO]; printf(" desel %d\n", d->desel);
  // no size, then a size
  MKMapView *z = [[MKMapView alloc] initWithFrame:NSZeroRect]; Del *dz = [Del new]; z.delegate = dz; [W.contentView addSubview:z]; z.region = REG(10,20,2,2); [z addAnnotation:pin(10,20)]; run(0.3); printf("no size: views %d", dz->views); [z setFrameSize:NSMakeSize(400,300)]; run(0.5); printf(" then %d\n", dz->views);
  [z showAnnotations:@[pin(200,200), pin(10,20), pin(12,22)] animated:NO]; run(0.3); show("show with an invalid one", z);
  printf("nan rect raises %s\n", raises(^{ [z setVisibleMapRect:MKMapRectMake(NAN,0,10,10)]; })); run(0.1); show("after nan", z);
  // rects
  printf("empty 0x0 %d 1x0 %d 0x1 %d -1x1 %d\n", MKMapRectIsEmpty(MKMapRectMake(0,0,0,0)), MKMapRectIsEmpty(MKMapRectMake(0,0,1,0)), MKMapRectIsEmpty(MKMapRectMake(0,0,0,1)), MKMapRectIsEmpty(MKMapRectMake(0,0,-1,1)));
  printf("touching side %d corner %d point inside %d\n", MKMapRectIntersectsRect(MKMapRectMake(0,0,10,10), MKMapRectMake(10,0,10,10)), MKMapRectIntersectsRect(MKMapRectMake(0,0,10,10), MKMapRectMake(10,10,10,10)), MKMapRectIntersectsRect(MKMapRectMake(0,0,10,10), MKMapRectMake(5,5,0,0)));
  // shapes
  CLLocationCoordinate2D sq[] = {{0,100},{0,101},{2,101},{2,100}}, hu[] = {{1e308,1e308},{1e308,1e308}}; CLLocationCoordinate2D k = [MKPolyline polylineWithCoordinates:sq count:4].coordinate; printf("line %.5f,%.5f\n", k.latitude, k.longitude); k = [MKPolyline polylineWithCoordinates:hu count:2].coordinate; printf("huge finite %d\n", isfinite(k.latitude) && isfinite(k.longitude));
  CLLocationCoordinate2D s2[] = {{10,110},{10,112},{12,112},{12,110}}; MKMultiPolyline *mp = [[MKMultiPolyline alloc] initWithPolylines:@[[MKPolyline polylineWithCoordinates:sq count:4],[MKPolyline polylineWithCoordinates:s2 count:4]]]; printf("multi %.5f,%.5f\n", mp.coordinate.latitude, mp.coordinate.longitude);
  MKMapPoint wp[] = {{0,0},{268435456,0},{268435456,268435456},{0,268435456}}; MKPolygon *w = [MKPolygon polygonWithPoints:wp count:4]; printf("world polygon y %.0f..%.0f box %.0fx%.0f\n", w.points[0].y, w.points[2].y, w.boundingMapRect.size.width, w.boundingMapRect.size.height);
  MKMapPoint xp[] = {{268000000,1e8},{269000000,1e8}}; MKPolyline *x = [MKPolyline polylineWithPoints:xp count:2]; printf("past the end x %.0f..%.0f box %.0f+%.0f\n", x.points[0].x, x.points[1].x, x.boundingMapRect.origin.x, x.boundingMapRect.size.width);
  printf("##### done\n"); } return 0; }
