// CFLAGS: -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* The Swift names of NLEmbedding that Xcode imports are exported. */
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void)
{
	int failures = 0;
	void *nl = dlopen("/usr/lib/swift/libswiftNaturalLanguage.dylib", RTLD_NOW);
	if (!nl) { printf("FAIL: %s\n", dlerror()); return 1; }
	static const char *const names[] = {
		"$sSo11NLEmbeddingC15NaturalLanguageE18enumerateNeighbors3for12maximumCount12distanceType5usingySaySdG_SiSo010NLDistanceJ0VSbSS_SdtXEtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE18enumerateNeighbors3for12maximumCount12distanceType5usingySS_SiSo010NLDistanceJ0VSbSS_SdtXEtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE5write_8language8revision2toySDySSSaySdGG_So10NLLanguageaSgSi10Foundation3URLVtKFZ",
		"$sSo11NLEmbeddingC15NaturalLanguageE6vector3forSaySdGSgSS_tF",
		"$sSo11NLEmbeddingC15NaturalLanguageE8distance7between3and0D4TypeSdSS_SSSo010NLDistanceG0VtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE9neighbors3for12maximumCount12distanceTypeSaySS_SdtGSaySdG_SiSo010NLDistanceI0VtF",
		"$sSo11NLEmbeddingC15NaturalLanguageE9neighbors3for12maximumCount12distanceTypeSaySS_SdtGSS_SiSo010NLDistanceI0VtF",
	};
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
		BOOL found = dlsym(nl, names[i]) != NULL;
		printf("%s: %s\n", found ? "ok" : "FAIL", names[i]);
		failures += !found;
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
