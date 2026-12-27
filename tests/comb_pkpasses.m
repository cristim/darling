// CFLAGS: -framework CoreServices -framework Foundation
// com.apple.pkpasses-data is declared: it conforms to public.data and has a description.
#import <CoreServices/CoreServices.h>
#import <Foundation/Foundation.h>

int main(void)
{
	CFStringRef type = CFSTR("com.apple.pkpasses-data");
	Boolean conforms = UTTypeConformsTo(type, CFSTR("public.data"));
	printf("%s conforms to public.data\n", conforms ? "ok" : "FAIL");
	CFStringRef description = UTTypeCopyDescription(type);
	printf("%s has a description\n", description ? "ok" : "FAIL");
	int failures = !conforms + !description;
	if (description)
		CFRelease(description);
	printf("%d failures\n", failures);
	return failures != 0;
}
