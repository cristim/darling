// CFLAGS: -framework CoreFoundation -framework CoreServices
// Test-only: how long until the first type is known.
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <unistd.h>
int main(void) {
	for (int i = 0; i < 80; i++) {
		if (UTTypeConformsTo(CFSTR("public.jpeg"), CFSTR("public.image"))) { printf("types known after about %d s\n", i); return 0; }
		sleep(1);
	}
	printf("FAIL no types after 80 s\n");
	return 1;
}
