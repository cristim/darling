// CFLAGS: -fno-objc-arc -fblocks -w -Isrc/external/objc4/test -O1 -lobjc
// Apple's test of the runtime, unchanged, for the guest tests.
#if __arm64__
#include "retain-release-helpers.m"
#else
#include <stdio.h>
int main(void) { puts("RESULT PASS not a test for this CPU"); return 0; }
#endif
