// Measures what Apple's annotation views draw: sizes, places and colors only.
#import <AppKit/AppKit.h>
#import <MapKit/MapKit.h>
static NSBitmapImageRep *shot(NSView *v, BOOL layer) {
    [v layoutSubtreeIfNeeded]; [v displayIfNeeded];
    NSBitmapImageRep *r = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:v.bounds.size.width pixelsHigh:v.bounds.size.height bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    if (layer) { NSGraphicsContext *c = [NSGraphicsContext graphicsContextWithBitmapImageRep:r]; [v.layer renderInContext:c.CGContext]; [c flushGraphics]; }
    else [v cacheDisplayInRect:v.bounds toBitmapImageRep:r];
    return r;
}
static void report(const char *name, NSView *v) {
    for (int layer = 0; layer < 2; layer++) {
        NSBitmapImageRep *r = shot(v, layer); int n = 0, x0 = 9999, y0 = 9999, x1 = -1, y1 = -1; NSCountedSet *set = [NSCountedSet set];
        for (int y = 0; y < r.pixelsHigh; y++) for (int x = 0; x < r.pixelsWide; x++) { NSColor *c = [[r colorAtX:x y:y] colorUsingColorSpace:NSColorSpace.sRGBColorSpace]; if (c.alphaComponent < 0.5) continue; n++; x0 = MIN(x0, x); x1 = MAX(x1, x); y0 = MIN(y0, y); y1 = MAX(y1, y); [set addObject:[NSString stringWithFormat:@"%d,%d,%d", (int)round(c.redComponent * 25) * 10, (int)round(c.greenComponent * 25) * 10, (int)round(c.blueComponent * 25) * 10]]; }
        NSArray *top = [set.allObjects sortedArrayUsingComparator:^(id a, id b) { return [@([set countForObject:b]) compare:@([set countForObject:a])]; }];
        NSMutableString *s = [NSMutableString string]; for (NSString *k in [top subarrayWithRange:NSMakeRange(0, MIN(4, top.count))]) [s appendFormat:@" %@x%lu", k, [set countForObject:k]];
        printf("%s %s view %.0fx%.0f painted %d box %d..%d %d..%d colors%s\n", name, layer ? "layer" : "cache", v.bounds.size.width, v.bounds.size.height, n, x0, x1, y0, y1, s.UTF8String);
    }
}
@interface D : NSObject <MKMapViewDelegate> @property (strong) NSMutableDictionary *views; @end
@implementation D
- (MKAnnotationView *)mapView:(MKMapView *)m viewForAnnotation:(id<MKAnnotation>)a { return self.views[a.title]; }
@end
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    NSImage *green = [NSImage imageWithSize:NSMakeSize(20, 10) flipped:NO drawingHandler:^(NSRect r) { [[NSColor colorWithSRGBRed:0 green:1 blue:0 alpha:1] set]; NSRectFill(NSMakeRect(0, 0, 20, 5)); [[NSColor colorWithSRGBRed:0 green:0 blue:1 alpha:1] set]; NSRectFill(NSMakeRect(0, 5, 20, 5)); return YES; }];
    MKMapView *map = [[MKMapView alloc] initWithFrame:NSMakeRect(0, 0, 600, 400)]; D *d = [D new]; d.views = [NSMutableDictionary dictionary]; map.delegate = d;
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 600, 400) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.contentView = map; [w orderFrontRegardless];
    map.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(0, 0), MKCoordinateSpanMake(8, 12));
    NSArray *names = @[ @"image", @"imagebig", @"imagesmall", @"marker", @"markertint", @"markertext", @"markerimage", @"markerglyphtint", @"pin", @"pinpurple", @"markerselected", @"markerown", @"ownpin", @"ownmarker", @"ownmarkerbig", @"ownpinafter" ]; int i = 0;
    for (NSString *n in names) {
        MKPointAnnotation *a = [MKPointAnnotation new]; a.title = n; a.coordinate = CLLocationCoordinate2DMake(-2 + 2 * (i / 6) + 0.1, -5 + 2 * (i % 6)); i++;
        MKAnnotationView *v;
        if ([n hasPrefix:@"ownpin"]) { v = [[MKPinAnnotationView alloc] initWithAnnotation:a reuseIdentifier:n]; v.image = green; if ([n isEqual:@"ownpinafter"]) ((MKPinAnnotationView *)v).pinTintColor = MKPinAnnotationView.purplePinColor; }
        else if ([n hasPrefix:@"ownmarker"]) { v = [[MKMarkerAnnotationView alloc] initWithAnnotation:a reuseIdentifier:n]; v.image = green; if ([n isEqual:@"ownmarkerbig"]) [v setFrameSize:NSMakeSize(40, 45)]; }
        else if ([n hasPrefix:@"image"]) { v = [[MKAnnotationView alloc] initWithAnnotation:a reuseIdentifier:n]; v.image = green; if ([n isEqual:@"imagebig"]) [v setFrameSize:NSMakeSize(40, 40)]; if ([n isEqual:@"imagesmall"]) [v setFrameSize:NSMakeSize(10, 4)]; }
        else if ([n hasPrefix:@"pin"]) { MKPinAnnotationView *p = [[MKPinAnnotationView alloc] initWithAnnotation:a reuseIdentifier:n]; if (i == 10) p.pinTintColor = MKPinAnnotationView.purplePinColor; v = p; }
        else { MKMarkerAnnotationView *m = [[MKMarkerAnnotationView alloc] initWithAnnotation:a reuseIdentifier:n]; v = m;
            if ([n isEqual:@"markertint"]) m.markerTintColor = [NSColor colorWithSRGBRed:0 green:0 blue:1 alpha:1];
            if ([n isEqual:@"markertext"]) m.glyphText = @"MM"; if ([n isEqual:@"markerimage"] || [n isEqual:@"markerglyphtint"]) m.glyphImage = green; if ([n isEqual:@"markerglyphtint"]) m.glyphTintColor = [NSColor colorWithSRGBRed:0 green:0 blue:0 alpha:1]; }
        d.views[n] = v; [map addAnnotation:a]; if ([n isEqual:@"markerselected"]) [map selectAnnotation:a animated:NO];
    }
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:4]];
    for (NSString *n in names) report(n.UTF8String, d.views[n]);
} return 0; }
