// CFLAGS: -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* The 15 names of PreviewsServicesUI that Xcode 26 imports are exported, and the type accessor returns real metadata. */
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
	int failures = 0;
	void *image = dlopen("/System/Library/PrivateFrameworks/PreviewsServicesUI.framework/PreviewsServicesUI", RTLD_NOW);
	if (!image) {
		printf("FAIL: %s\n", dlerror());
		return 1;
	}
	static const char *const names[] = {
		"$s18PreviewsServicesUI22SuppressedPresentationO10fontPickeryA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO10printPanelyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO10shareSheetyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO11colorPickeryA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO14documentPickeryA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO15documentBrowseryA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO15sceneActivationyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO5childyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO5sheetyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO7unknownyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationO8appModalyA2CmFWC",
		"$s18PreviewsServicesUI22SuppressedPresentationOMa",
		"$s18PreviewsServicesUI22SuppressedPresentationOMn",
		"$s18PreviewsServicesUI22SuppressedPresentationOSHAAMc",
		"$s18PreviewsServicesUI22SuppressedPresentationOSYAAMc",
	};
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
		void *found = dlsym(image, names[i]);
		size_t length = strlen(names[i]);
		if (found && strcmp(names[i] + length - 2, "Ma") == 0)
			found = ((void *(*)(size_t))found)(0);
		if (!found) {
			printf("FAIL: %s\n", names[i]);
			failures++;
		}
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
