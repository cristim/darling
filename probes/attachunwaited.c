// PT_ATTACHEXC without an exception port: is a stop nobody waited for still reported after PT_CONTINUE, after a second
// signal, or after the process is detached? Public API only.
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/ptrace.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

static void nothing(int s) {}

static void waits(const char *when, pid_t pid) {
	printf("%-34s", when);
	for (int i = 0; i < 3; i++) {
		int status = -1;
		pid_t r = waitpid(pid, &status, WUNTRACED | WNOHANG);
		if (r == pid)
			printf(" child(%#x)", status);
		else
			printf(" %s", r == 0 ? "0" : strerror(errno));
	}
	printf("\n");
}

static pid_t start(void) {
	pid_t pid = fork();
	if (pid == 0) {
		signal(SIGUSR1, nothing);
		signal(SIGUSR2, nothing);
		alarm(60);
		for (;;) usleep(1000);
	}
	usleep(200000);
	printf("attach: %s\n", ptrace(PT_ATTACHEXC, pid, 0, 0) == 0 ? "ok" : strerror(errno));
	usleep(300000);
	return pid;
}

static void end(pid_t pid) { kill(pid, SIGKILL); waitpid(pid, NULL, 0); }

int main(void) {
	setvbuf(stdout, NULL, _IONBF, 0);
	pid_t pid = start();
	ptrace(PT_CONTINUE, pid, (caddr_t)1, 0);
	usleep(300000);
	waits("continued before any wait", pid);
	end(pid);
	pid = start();
	kill(pid, SIGUSR1);
	usleep(300000);
	kill(pid, SIGUSR2);
	usleep(300000);
	waits("two more signals before any wait", pid);
	end(pid);
	pid = start();
	printf("detach: %s\n", ptrace(PT_DETACH, pid, (caddr_t)1, 0) == 0 ? "ok" : strerror(errno));
	usleep(300000);
	waits("detached before any wait", pid);
	end(pid);
	printf("END\n");
	return 0;
}
