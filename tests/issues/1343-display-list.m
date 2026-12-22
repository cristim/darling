// CFLAGS: -framework Foundation -framework CoreGraphics
// The reporter's program, run with no display. Reported failure: "Segmentation fault: 11".
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <signal.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>

static void reported_program(void)
{
	@autoreleasepool {
		uint32_t maxDisplays = 0;
		CGDirectDisplayID *activeDisplays = NULL;
		uint32_t displayCount = 0;
		CGError error = CGGetActiveDisplayList(maxDisplays, activeDisplays, &displayCount);

		printf("CGGetActiveDisplayList returned %d, displayCount %u\n", (int)error, displayCount);
	}
}

int main(int argc, char **argv)
{
	struct rlimit no_core = {0, 0};
	char cwd[1024];
	int status = 0, waited;
	pid_t child;

	setvbuf(stdout, NULL, _IONBF, 0);
	setrlimit(RLIMIT_CORE, &no_core);
	if (argc > 1) {
		reported_program();
		return 0;
	}
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	unsetenv("DISPLAY");
	unsetenv("WAYLAND_DISPLAY");
	child = fork();
	if (child == 0) {
		execl(argv[0], argv[0], "child", (char *)NULL);
		_exit(127);
	}
	for (waited = 0; waited < 300; waited++) {
		if (waitpid(child, &status, WNOHANG) == child)
			break;
		usleep(100000);
	}
	if (waited == 300) {
		kill(child, SIGKILL);
		printf("RESULT 1343: cannot tell: the call did not return in 30 s\n");
		return 0;
	}
	if (WIFSIGNALED(status) && (WTERMSIG(status) == SIGSEGV || WTERMSIG(status) == SIGBUS)) {
		printf("RESULT 1343: reproduced: killed by signal %d\n", WTERMSIG(status));
		return 1;
	}
	if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
		printf("RESULT 1343: cannot tell: the program ended with wait status 0x%x\n", status);
		return 0;
	}
	printf("RESULT 1343: not reproduced: the program returns without a display\n");
	return 0;
}
