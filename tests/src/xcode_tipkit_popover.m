// CFLAGS: -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* Verifies TipKit exports the generic TipNSPopover.init(_:delegate:actionHandler:) for `some Tip` (macOS 14 / Xcode 26)
 * alongside the existing `any Tip` initializer. */
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>

int main(void)
{
	int failures = 0;
	void *image = dlopen("/System/Library/Frameworks/TipKit.framework/TipKit", RTLD_NOW);
	if (!image) {
		printf("FAIL: dlopen TipKit: %s\n", dlerror());
		return 1;
	}
	static const char *const names[] = {
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerACx_So0C8Delegate_pSgyAA4TipsO6ActionVctcAA0A0RzlufC",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerAcA0A0_p_So0C8Delegate_pSgyAA4TipsO6ActionVctcfC",
		"$s6TipKit0A9NSPopoverCMa",
	};
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
		void *found = dlsym(image, names[i]);
		if (!found) {
			printf("FAIL: missing %s\n", names[i]);
			failures++;
		}
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
