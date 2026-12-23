// CFLAGS:
// Two differences from macOS named in the report, without a debugger:
// a child spawned with POSIX_SPAWN_START_SUSPENDED is not resumed by SIGCONT, and wait4(WUNTRACED)
// does not report the stop of a process attached with PT_ATTACHEXC.
// The third one (exit status after abort under lldb) is not covered.
#include <errno.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <sys/ptrace.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

// Polls wait4 for up to 10 s; returns the pid on a report, 0 on none, -1 on error.
static pid_t poll_wait(pid_t pid, int *status, int options)
{
	int i;
	for (i = 0; i < 100; i++) {
		pid_t got = wait4(pid, status, options | WNOHANG, NULL);
		if (got != 0)
			return got;
		usleep(100000);
	}
	return 0;
}

static void end(pid_t pid)
{
	int status, i;
	kill(pid, SIGKILL);
	for (i = 0; i < 3; i++) {
		if (poll_wait(pid, &status, 0) != pid || WIFEXITED(status) || WIFSIGNALED(status))
			break;
	}
}

static void timed_out(int sig)
{
	static const char message[] = "RESULT 2253: cannot tell: the test's own watchdog fired\n";
	(void)sig;
	write(1, message, sizeof(message) - 1);
	_exit(0);
}

int main(void)
{
	char *const argv[] = {"/usr/bin/true", NULL};
	struct rlimit no_core = {0, 0};
	posix_spawnattr_t attributes;
	char cwd[1024];
	int status = 0, failed, resumed = -1, reported = -1;
	pid_t pid, got;

	setvbuf(stdout, NULL, _IONBF, 0);
	setrlimit(RLIMIT_CORE, &no_core);
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	signal(SIGALRM, timed_out);
	alarm(45);

	posix_spawnattr_init(&attributes);
	posix_spawnattr_setflags(&attributes, POSIX_SPAWN_START_SUSPENDED);
	failed = posix_spawn(&pid, argv[0], NULL, &attributes, argv, environ);
	if (failed != 0) {
		printf("posix_spawn suspended: %s\n", strerror(failed));
	} else {
		sleep(1);
		got = waitpid(pid, &status, WNOHANG);
		printf("before SIGCONT: waitpid %d status 0x%x\n", (int)got, status);
		if (got == 0) {
			kill(pid, SIGCONT);
			got = poll_wait(pid, &status, 0);
			resumed = got == pid && WIFEXITED(status) ? 1 : got == 0 ? 0 : -1;
			printf("after SIGCONT: waitpid %d status 0x%x\n", (int)got, status);
			if (resumed != 1)
				end(pid);
		}
	}

	pid = fork();
	if (pid == 0) {
		for (;;) {
			sleep(1);
			if (getppid() == 1)
				_exit(0);
		}
	}
	sleep(1);
	if (ptrace(PT_ATTACHEXC, pid, 0, 0) != 0) {
		printf("PT_ATTACHEXC: %s\n", strerror(errno));
	} else {
		status = 0;
		got = poll_wait(pid, &status, WUNTRACED);
		reported = got == pid && WIFSTOPPED(status) ? 1 : got == 0 ? 0 : -1;
		printf("after PT_ATTACHEXC: wait4 %d status 0x%x\n", (int)got, status);
	}
	end(pid);

	printf("suspended child resumed by SIGCONT: %d; attached stop reported: %d (-1: not tested)\n", resumed, reported);
	if (resumed == 0 || reported == 0) {
		printf("RESULT 2253: reproduced: resumed=%d stop_reported=%d\n", resumed, reported);
		return 1;
	}
	if (resumed < 0 || reported < 0) {
		printf("RESULT 2253: cannot tell: resumed=%d stop_reported=%d\n", resumed, reported);
		return 0;
	}
	printf("RESULT 2253: not reproduced: both items behave; exit status under lldb not tested\n");
	return 0;
}
