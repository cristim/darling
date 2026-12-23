// CFLAGS: -O1 -framework ExceptionHandling -Wl,-dyld_env,DYLD_FRAMEWORK_PATH=/tmp/applebump-dyldenv
// A program can carry DYLD_FRAMEWORK_PATH in its LC_DYLD_ENVIRONMENT load command; dyld has to look there first.
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define DIR "/tmp/applebump-dyldenv"

int main(int argc, char **argv)
{
	if (argc == 1) {
		if (system("rm -rf " DIR " && mkdir " DIR " && cp -R /System/Library/Frameworks/ExceptionHandling.framework " DIR "/") != 0) {
			printf("RESULT SKIP cannot copy the framework\n");
			return 77;
		}
		execl(argv[0], argv[0], "again", (char *)NULL);
		perror("execl");
		return 1;
	}
	const char *name = "none";
	for (uint32_t i = 0; i < _dyld_image_count(); i++) {
		if (strstr(_dyld_get_image_name(i), "ExceptionHandling.framework") != NULL)
			name = _dyld_get_image_name(i);
	}
	int ok = strstr(name, "applebump-dyldenv") != NULL;
	printf("%s: loaded %s\n", ok ? "PASS" : "FAIL", name);
	system("rm -rf " DIR);
	return !ok;
}
