// CFLAGS: -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* The Swift names of NLEmbedding and TipNSPopover that Xcode imports are exported. */
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void)
{
	int failures = 0;
	void *nl = dlopen("/usr/lib/swift/libswiftNaturalLanguage.dylib", RTLD_NOW);
	void *tips = dlopen("/System/Library/Frameworks/TipKit.framework/TipKit", RTLD_NOW);
	if (!nl || !tips) { printf("FAIL: %s\n", dlerror()); return 1; }
	static const char *const names[] = {
		"$sSo11NLEmbeddingC15NaturalLanguageE18enumerateNeighbors3for12maximumCount12distanceType5usingySaySdG_SiSo010NLDistanceJ0VSbSS_SdtXEtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE18enumerateNeighbors3for12maximumCount12distanceType5usingySS_SiSo010NLDistanceJ0VSbSS_SdtXEtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE5write_8language8revision2toySDySSSaySdGG_So10NLLanguageaSgSi10Foundation3URLVtKFZ",
		"$sSo11NLEmbeddingC15NaturalLanguageE6vector3forSaySdGSgSS_tF",
		"$sSo11NLEmbeddingC15NaturalLanguageE8distance7between3and0D4TypeSdSS_SSSo010NLDistanceG0VtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE9neighbors3for12maximumCount12distanceTypeSaySS_SdtGSaySdG_SiSo010NLDistanceI0VtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE9neighbors3for12maximumCount12distanceTypeSaySS_SdtGSS_SiSo010NLDistanceI0VtF",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerAcA0A0_p_So0C8Delegate_pSgyAA4TipsO6ActionVctcfc",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerAcA0A0_p_So0C8Delegate_pSgyAA4TipsO6ActionVctcfC",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerAcA0A0_p_So0C8Delegate_pSgyAA4TipsO6ActionVctcfCTj",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerAcA0A0_p_So0C8Delegate_pSgyAA4TipsO6ActionVctcfCTq",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerACx_So0C8Delegate_pSgyAA4TipsO6ActionVctcAA0A0Rzlufc",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerACx_So0C8Delegate_pSgyAA4TipsO6ActionVctcAA0A0RzlufC",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerACx_So0C8Delegate_pSgyAA4TipsO6ActionVctcAA0A0RzlufCTj",
		"$s6TipKit0A9NSPopoverC_8delegate13actionHandlerACx_So0C8Delegate_pSgyAA4TipsO6ActionVctcAA0A0RzlufCTq",
	};
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
		BOOL found = dlsym(strstr(names[i], "6TipKit") ? tips : nl, names[i]) != NULL;
		printf("%s: %s\n", found ? "ok" : "FAIL", names[i]);
		failures += !found;
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
