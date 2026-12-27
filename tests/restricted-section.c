// CFLAGS: -O1 -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null
// A program with a __RESTRICT section ignores DYLD_* variables. Like restricted-env.c, which has a program without it.
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

#define INSERTED "/usr/lib/libz.1.dylib"
extern char **environ;

// bit 0: a DYLD_ variable is set, bit 1: the library is loaded
static int state(void)
{
	int bits = 0;
	for (char **e = environ; *e; ++e) if (strncmp(*e, "DYLD_", 5) == 0) bits |= 1;
	for (uint32_t i = 0; i < _dyld_image_count(); ++i) if (strstr(_dyld_get_image_name(i), "/libz.")) bits |= 2;
	return bits;
}

// Exit status of `program child [next]`, started with the variable set.
static int run(const char *program, const char *next)
{
	int status;
	pid_t pid = fork();
	if (pid == 0) {
		setenv("DYLD_INSERT_LIBRARIES", INSERTED, 1);
		execl(program, program, "child", next, NULL);
		_exit(99);
	}
	if (pid < 0 || waitpid(pid, &status, 0) != pid) return -1;
	return WIFEXITED(status) ? WEXITSTATUS(status) : 1000 + WTERMSIG(status);
}

static int check(const char *what, int got, int expected)
{
	printf("%s: %s: %d, expected %d\n", got == expected ? "PASS" : "FAIL", what, got, expected);
	return got != expected;
}

int main(int argc, char **argv)
{
	char self[1024];
	uint32_t size = sizeof self;
	int failed = 0;

	if (argc > 1 && strcmp(argv[1], "child") == 0) {
		if (argc > 2) { execl(argv[2], argv[2], "child", NULL); return 98; }
		return state();
	}
	if (_NSGetExecutablePath(self, &size) != 0) { puts("FAIL: setup"); return 1; }
	failed |= check("__RESTRICT section", run(self, NULL), 0);
	return failed;
}
