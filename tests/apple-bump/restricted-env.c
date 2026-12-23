// CFLAGS: -O1
// Set-user-ID and set-group-ID programs ignore DYLD_* variables and don't pass them on to the programs they start.
#include <fcntl.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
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

static int copy(const char *from, const char *to, mode_t mode)
{
	char buffer[65536];
	ssize_t n;
	int in = open(from, O_RDONLY), out = open(to, O_WRONLY | O_CREAT | O_TRUNC, 0755);
	if (in < 0 || out < 0) return -1;
	while ((n = read(in, buffer, sizeof buffer)) > 0) if (write(out, buffer, n) != n) return -1;
	close(in);
	close(out);
	return n < 0 ? -1 : chmod(to, mode);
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
	char self[1024], directory[] = "/tmp/restricted.XXXXXX", normal[64], setuid_[64], setgid_[64];
	uint32_t size = sizeof self;
	int failed = 0;

	if (argc > 1 && strcmp(argv[1], "child") == 0) {
		if (argc > 2) { execl(argv[2], argv[2], "child", NULL); return 98; }
		return state();
	}
	if (_NSGetExecutablePath(self, &size) != 0 || !mkdtemp(directory)) { puts("FAIL: setup"); return 1; }
	snprintf(normal, sizeof normal, "%s/normal", directory);
	snprintf(setuid_, sizeof setuid_, "%s/setuid", directory);
	snprintf(setgid_, sizeof setgid_, "%s/setgid", directory);
	if (copy(self, normal, 0755) || copy(self, setuid_, 04755) || copy(self, setgid_, 02755)) { puts("FAIL: copies"); return 1; }

	failed |= check("normal", run(normal, NULL), 3);
	failed |= check("setuid", run(setuid_, NULL), 0);
	failed |= check("setgid", run(setgid_, NULL), 0);
	failed |= check("normal, started by setuid", run(setuid_, normal), 0);
	unlink(normal), unlink(setuid_), unlink(setgid_), rmdir(directory);
	return failed;
}
