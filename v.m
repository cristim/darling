#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>
#include <stdio.h>
static void v(const char *n, MKAnnotationView *a) { CGRect f = a.frame; printf("A6 %s frame %g %g %g %.6g center %g %.6g callout %g %g enabled %d\n", n, f.origin.x, f.origin.y, f.size.width, f.size.height, a.centerOffset.x, a.centerOffset.y, a.calloutOffset.x, a.calloutOffset.y, a.enabled); }
static void c(const char *n, UIColor *k) { CGFloat r = 0, g = 0, b = 0, a = 0; [k getRed:&r green:&g blue:&b alpha:&a]; printf("A6 color %s %g %g %g %g\n", n, r * 255, g * 255, b * 255, a); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(30); int w = atoi(argv[1]); @autoreleasepool {
	if (w == 0) v("plain", [[MKAnnotationView alloc] initWithAnnotation:nil reuseIdentifier:@"a"]);
	if (w == 1) v("pin", [[MKPinAnnotationView alloc] initWithAnnotation:nil reuseIdentifier:@"a"]);
	if (w == 2) v("marker", [[MKMarkerAnnotationView alloc] initWithAnnotation:nil reuseIdentifier:@"a"]);
	if (w == 3) { c("red", MKPinAnnotationView.redPinColor); c("green", MKPinAnnotationView.greenPinColor); c("purple", MKPinAnnotationView.purplePinColor); }
	if (w == 4) { UIGraphicsBeginImageContext(CGSizeMake(12, 7)); UIImage *i = UIGraphicsGetImageFromCurrentImageContext(); MKAnnotationView *a = [[MKAnnotationView alloc] initWithAnnotation:nil reuseIdentifier:@"a"]; a.image = i; v("image", a); a.image = nil; v("image gone", a); }
	if (w == 5) { MKCompassButton *b = [MKCompassButton compassButtonWithMapView:nil]; printf("A6 compass %g %g vis %ld\n", b.frame.size.width, b.frame.size.height, (long)b.compassVisibility); }
	if (w == 6) { MKMapView *m = [[MKMapView alloc] initWithFrame:CGRectMake(1, 2, 30, 40)]; printf("A6 map %g %g %g %g\n", m.frame.origin.x, m.frame.origin.y, m.frame.size.width, m.frame.size.height); }
	} return 0; }
