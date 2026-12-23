// Values of the public display configuration constants. Public API only.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

#define SHOW(name) printf("M: %s = %lld\n", #name, (long long)(name))

int main(void)
{
	SHOW(kCGConfigureForAppOnly);
	SHOW(kCGConfigureForSession);
	SHOW(kCGConfigurePermanently);
	SHOW(kCGNullDirectDisplay);
	printf("M: size of CGConfigureOption = %zu\n", sizeof(CGConfigureOption));
	printf("M: size of the fade interval type = %zu\n", sizeof(CGDisplayFadeInterval));
	printf("M: end\n");
	return 0;
}
