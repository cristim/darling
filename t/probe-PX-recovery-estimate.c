// clang -o probe-PX probe-PX-recovery-estimate.c -framework CoreServices -framework CoreFoundation && ./probe-PX
// What CSDiskSpaceGetRecoveryEstimate answers for various URLs. Printf only. Measured on a build machine's
// volume, which says nothing about how much another one could recover.
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <unistd.h>

static void run(const char* name, CFURLRef url)
{
	printf("PX: %s: %llu\n", name, (unsigned long long) CSDiskSpaceGetRecoveryEstimate(url));
}

static CFURLRef path(CFStringRef p)
{
	return CFURLCreateWithFileSystemPath(NULL, p, kCFURLPOSIXPathStyle, true);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);
	run("/", path(CFSTR("/")));
	run("/tmp", path(CFSTR("/tmp")));
	run("/dev", path(CFSTR("/dev")));
	run("missing path", path(CFSTR("/no-such-directory")));
	run("https URL", CFURLCreateWithString(NULL, CFSTR("https://example.com/"), NULL));
	// Last: the parameter may not take NULL.
	printf("PX: NULL next\n");
	run("NULL", NULL);
	return 0;
}
