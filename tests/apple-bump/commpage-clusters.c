// The CPU cluster count and the CPU to cluster map in the comm page, as the guest sees them, and libplatform's
// timing safe calls, which use DIT and SB only when the capability bits say so.
#include <stdint.h>
#include <stdio.h>
#include <sys/sysctl.h>

#if defined(__arm64__)
#define BASE 0x0000000FFFFFC000ULL
#define CLUSTERS 0x02F
#define MAP 0x200
#else
#define BASE 0x00007fffffe00000ULL
#define CLUSTERS 0x037
#define MAP 0x108
#endif

typedef uint64_t ts_token;
extern ts_token timingsafe_enable_if_supported(void) __attribute__((weak_import));
extern void timingsafe_restore_if_supported(ts_token) __attribute__((weak_import));

int main(void)
{
	const volatile uint8_t* page = (const volatile uint8_t*) BASE;
	int failures = 0, ncpu = 0;
	size_t size = sizeof(ncpu);
	sysctlbyname("hw.logicalcpu_max", &ncpu, &size, NULL, 0);
	printf("clusters %d, physical %d, logical %d, hw.logicalcpu_max %d\n", page[CLUSTERS], page[0x35], page[0x36], ncpu);
	if (page[CLUSTERS] != 1)
		printf("FAIL: one cluster\n"), failures++;
	if (page[0x36] == 0 || page[0x36] != ncpu)
		printf("FAIL: logical CPUs\n"), failures++;
	for (int i = 0; i < 256; i++)
		if (page[MAP + i] >= 1 && i < ncpu) {
			printf("FAIL: CPU %d is in cluster %d\n", i, page[MAP + i]);
			failures++;
		}
	if (timingsafe_enable_if_supported && timingsafe_restore_if_supported) {
		for (int i = 0; i < 1000; i++)
			timingsafe_restore_if_supported(timingsafe_enable_if_supported());
		printf("timing safe calls returned\n");
	} else
		printf("no timing safe calls in this libplatform\n");
	printf(failures ? "RESULT FAIL\n" : "RESULT PASS\n");
	return failures != 0;
}
