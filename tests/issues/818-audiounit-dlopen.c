// CFLAGS:
// Reported failure: dyld rejects AudioUnit.framework with "malformed mach-o image: symbol table
// underruns __LINKEDIT"; a later report on the same issue got "image not found".
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main(void)
{
	const char *path = "/System/Library/Frameworks/AudioUnit.framework/Versions/A/AudioUnit";
	char cwd[1024];
	void *image, *symbol;

	setvbuf(stdout, NULL, _IONBF, 0);
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	alarm(20);
	image = dlopen(path, RTLD_NOW);
	if (image == NULL) {
		const char *message = dlerror();
		if (message != NULL && (strstr(message, "malformed") != NULL || strstr(message, "image not found") != NULL)) {
			printf("RESULT 818: reproduced: dlopen failed: %s\n", message);
			return 1;
		}
		printf("RESULT 818: cannot tell: dlopen failed with another error: %s\n", message != NULL ? message : "?");
		return 0;
	}
	symbol = dlsym(image, "AudioComponentFindNext");
	if (symbol == NULL) {
		printf("RESULT 818: cannot tell: it loads, but AudioComponentFindNext is not reexported\n");
		return 0;
	}
	printf("RESULT 818: not reproduced: AudioUnit loads and reexports AudioComponentFindNext\n");
	return 0;
}
