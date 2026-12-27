// The radius behind MKMetersBetweenMapPoints, from pairs at several latitudes. Prints numbers only.
#import <MapKit/MapKit.h>
#include <stdio.h>
int main(void) { double p[][4] = {{0,0,0,1},{0,0,1,0},{10,0,10,1},{30,0,30,1},{45,0,45,1},{60,0,60,1},{80,0,80,1},{10,0,60,0},{60,0,10,0},{-30,0,30,0},{45,0,46,0},{60,0,61,0}};
	for (int i = 0; i < 12; i++) { CLLocationCoordinate2D a = {p[i][0], p[i][1]}, b = {p[i][2], p[i][3]}; double la = a.latitude * M_PI / 180, lb = b.latitude * M_PI / 180, s = sin((lb - la) / 2), t = sin((b.longitude - a.longitude) * M_PI / 360); double angle = 2 * asin(sqrt(s * s + cos(la) * cos(lb) * t * t)), m = MKMetersBetweenMapPoints(MKMapPointForCoordinate(a), MKMapPointForCoordinate(b)); printf("%.0f,%.0f - %.0f,%.0f: %.4f radius %.3f\n", p[i][0], p[i][1], p[i][2], p[i][3], m, m / angle); }
	double zoom[] = {4, 2, 1, .5, .25, .125, .0625, .03125, .01, .0001}; for (int i = 0; i < 10; i++) printf("road %.5f: %.6f\n", zoom[i], MKRoadWidthAtZoomScale(zoom[i])); return 0; }
