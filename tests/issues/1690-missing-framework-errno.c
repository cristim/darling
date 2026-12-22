// CFLAGS:
// Reported failure: dyld's search for a framework that is not installed gets "stat() failed with
// errno=63" (ENAMETOOLONG) instead of "no such file".
#include <dlfcn.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

int main(void)
{
	static const char *const roots[] = {"~", "", "/Network", "/System"};
	char path[2048], cwd[1024];
	struct stat status;
	const char *message;
	int i, bad = 0, other = 0;

	setvbuf(stdout, NULL, _IONBF, 0);
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	alarm(20);
	for (i = 0; i < 4; i++) {
		snprintf(path, sizeof(path), "%s/Library/Frameworks/Ogg.framework/Versions/A/Ogg",
			roots[i][0] == '~' ? getenv("HOME") : roots[i]);
		errno = 0;
		if (stat(path, &status) == 0) {
			printf("exists: %s\n", path);
			other++;
			continue;
		}
		printf("stat %s: errno %d\n", path, errno);
		if (errno == ENAMETOOLONG)
			bad++;
		else if (errno != ENOENT)
			other++;
	}
	if (dlopen("@rpath/Ogg.framework/Versions/A/Ogg", RTLD_NOW) != NULL) {
		other++;
	} else if ((message = dlerror()) == NULL) {
		other++;
	} else {
		printf("dlopen: %s\n", message);
		if (strstr(message, "errno=63") != NULL)
			bad++;
	}
	if (bad != 0) {
		printf("RESULT 1690: reproduced: %d lookups of a missing framework fail with ENAMETOOLONG\n", bad);
		return 1;
	}
	if (other != 0) {
		printf("RESULT 1690: cannot tell: %d lookups gave another answer than 'no such file'\n", other);
		return 0;
	}
	printf("RESULT 1690: not reproduced: missing frameworks answer ENOENT (see also the Boxer run)\n");
	return 0;
}
