// CFLAGS: -O1 -lutil
// libutil: numbers with units, and a pid file that a second process finds locked.
#include <errno.h>
#include <fcntl.h>
#include <libutil.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static int bad;

static void expect(int ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	bad |= !ok;
}

static void human(int64_t number, int flags, const char* expected)
{
	char text[5] = "";

	humanize_number(text, sizeof(text), number, "", HN_AUTOSCALE, flags);
	printf("%lld is \"%s\", want \"%s\"\n", (long long)number, text, expected);
	expect(!strcmp(text, expected), "humanize_number");
}

static void pidFile(void)
{
	char path[64], text[32] = "";
	pid_t other = 0;
	int status = -1;

	snprintf(path, sizeof(path), "/tmp/libutil-%d.pid", (int)getpid());
	struct pidfh* file = pidfile_open(path, 0600, &other);
	expect(file && !pidfile_write(file), "pidfile_open and pidfile_write");
	if (!file)
		return;
	int reader = open(path, O_RDONLY);
	expect(reader >= 0 && read(reader, text, sizeof(text) - 1) > 0 && atoi(text) == getpid(), "the file holds the pid");
	close(reader);
	fflush(stdout);
	pid_t child = fork();
	if (!child) {
		pid_t owner = 0;
		errno = 0;
		struct pidfh* second = pidfile_open(path, 0600, &owner);
		_exit(!second && errno == EEXIST && owner == getppid() ? 0 : 1);
	}
	waitpid(child, &status, 0);
	expect(status == 0, "a second process gets EEXIST and the owner's pid");
	expect(!pidfile_remove(file) && access(path, F_OK), "pidfile_remove");
}

int main(void)
{
	uint64_t number = 0;

	human(1234567, HN_DECIMAL | HN_NOSPACE | HN_B, "1.2M");
	human(512, HN_DECIMAL | HN_NOSPACE | HN_B, "512B");
	human(1500, HN_DECIMAL | HN_NOSPACE | HN_DIVISOR_1000, "1.5k");
	expect(!expand_number("10k", &number) && number == 10240, "expand_number 10k");
	expect(!expand_number("3G", &number) && number == 3221225472, "expand_number 3G");
	errno = 0;
	expect(expand_number("10x", &number) == -1 && errno == EINVAL, "expand_number refuses an unknown unit");
	errno = 0;
	expect(expand_number("64E", &number) == -1 && errno == ERANGE, "expand_number refuses what does not fit");
	pidFile();
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
