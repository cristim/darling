// CFLAGS: -framework CoreServices -framework CoreFoundation -DDARLING=1
//
// CSDiskSpaceGetRecoveryEstimate: an estimate for a volume is not more than the volume holds. Darling has
// nothing that it could purge and answers 0, also for URLs that name no volume (the DARLING part).
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <sys/mount.h>
#include <unistd.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL: %s (line %d)\n", #c, __LINE__); failures++; } } while (0)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	struct statfs volume;
	EXPECT(statfs("/", &volume) == 0);
	CFURLRef root = CFURLCreateWithFileSystemPath(NULL, CFSTR("/"), kCFURLPOSIXPathStyle, true);
	UInt64 estimate = CSDiskSpaceGetRecoveryEstimate(root);
	EXPECT(estimate <= (UInt64) volume.f_blocks * volume.f_bsize);

#ifdef DARLING
	EXPECT(estimate == 0);
	CFURLRef web = CFURLCreateWithString(NULL, CFSTR("https://example.com/"), NULL);
	EXPECT(CSDiskSpaceGetRecoveryEstimate(web) == 0);
	EXPECT(CSDiskSpaceGetRecoveryEstimate(NULL) == 0);
	CFRelease(web);
#endif

	CFRelease(root);
	printf(failures ? "FAILED\n" : "PASS\n");
	return failures != 0;
}
