#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <math.h>
int main(void) { @autoreleasepool {
	const char *bools[] = { "MapKitIdiomIsMacCatalyst", "_MKIsIOSARMAppOnMac", "_MKMapViewUseModernControls", "MKGetHasUserConsentedToAddingContributions" };
	for (int i = 0; i < 4; i++) {
		BOOL (*f)(void) = dlsym(RTLD_DEFAULT, bools[i]);
		printf("%s %d\n", bools[i], f ? f() : -1);
	}
	const char *floats[] = { "MKPopoverSmallCalloutHeight", "MKTransitArtworkIncidentBadgeBottomOffset", "MKTransitArtworkIncidentBadgeTrailingOffset", "MKTransitInfoLabelViewNoMaxWidth", "_MKURLHandlerDefaultZoomLevel", "_MKAttributionBadgePaddingVertical" };
	for (int i = 0; i < 6; i++) {
		double *v = dlsym(RTLD_DEFAULT, floats[i]);
		if (v) printf("%s %g\n", floats[i], *v); else printf("%s missing\n", floats[i]);
	}
} return 0; }
