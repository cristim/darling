// CFLAGS: -fno-objc-arc -fblocks -w -Isrc/external/objc4/test -O1 -lobjc
// Apple's test of the runtime, unchanged, for the guest tests.
#include <crt_externs.h>
#include <stdlib.h>
#include <unistd.h>
__attribute__((constructor(101))) static void setTestEnvironment(void)
{
	if (getenv("OBJC4_TEST_ENV"))
		return;
	setenv("OBJC4_TEST_ENV", "1", 1);
	setenv("OBJC_DEBUG_SCRIBBLE_CACHES", "YES", 1);
	execv((*_NSGetArgv())[0], *_NSGetArgv());
	_exit(99);
}
#include "restartableRangesSynchronizeStress.m"
