// CFLAGS: -fno-objc-arc -fblocks -w -Isrc/external/objc4/test -O1 -framework Foundation -lobjc
// Apple's test of the runtime, unchanged, for the guest tests.
#if __x86_64__
#include "rr-sidetable.m"
#else
#include <stdio.h>
int main(void) { puts("RESULT PASS not a test for this CPU"); return 0; }
#endif
