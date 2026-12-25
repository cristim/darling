// CFLAGS: -fno-objc-arc -fblocks -w -Isrc/external/objc4/test -O1 -lobjc
// Apple's test of the arm64 retain and release helpers, unchanged, but it prints each step.
#if __arm64__
#include <stdlib.h>
__attribute__((constructor)) static void verbose(void) { setenv("VERBOSE", "2", 1); }
#include "retain-release-helpers.m"
#else
#include <stdio.h>
int main(void) { puts("RESULT PASS not a test for this CPU"); return 0; }
#endif
