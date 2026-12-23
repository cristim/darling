// CFLAGS:
// What happens to a process attached with PT_ATTACHEXC when its tracer registers no exception port? Prints whether
// it runs, what wait4 reports, and what PT_CONTINUE and a further signal do. Public API only.
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/ptrace.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

static volatile long *shared; // [0] counts while the child runs, [1] counts SIGUSR1

static void usr1(int s) { shared[1]++; }

static void observe(const char *when, pid_t pid) {
	long before = shared[0];
	usleep(300000);
	printf("%-28s runs=%s usr1=%ld", when, shared[0] != before ? "yes" : "no", shared[1]);
	for (int i = 0; i < 3; i++) {
		int status = -1;
		pid_t r = waitpid(pid, &status, WUNTRACED | WNOHANG);
		printf(" wait=%s", r == pid ? "child" : r == 0 ? "0" : strerror(errno));
		if (r == pid)
			printf("(%#x)", status);
	}
	printf("\n");
}

static void step(const char *what, int r) { printf("%s: %s\n", what, r == 0 ? "ok" : strerror(errno)); }

int main(void) {
	setvbuf(stdout, NULL, _IONBF, 0);
	shared = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED, -1, 0);
	for (int request = PT_ATTACHEXC, round = 0; round < 2; round++) {
		shared[0] = shared[1] = 0;
		printf("== %s\n", round == 0 ? "PT_ATTACHEXC" : "PT_ATTACH");
		pid_t pid = fork();
		if (pid == 0) {
			signal(SIGUSR1, usr1);
			alarm(60);
			for (;;) { shared[0]++; usleep(1000); }
		}
		observe("before", pid);
		step("attach", ptrace(request, pid, 0, 0));
		observe("attached", pid);
		step("continue", ptrace(PT_CONTINUE, pid, (caddr_t)1, 0));
		observe("continued", pid);
		step("kill SIGUSR1", kill(pid, SIGUSR1));
		observe("after SIGUSR1", pid);
		step("continue with SIGUSR1", ptrace(PT_CONTINUE, pid, (caddr_t)1, SIGUSR1));
		observe("continued with SIGUSR1", pid);
		step("detach", ptrace(PT_DETACH, pid, (caddr_t)1, 0));
		observe("detached", pid);
		kill(pid, SIGKILL);
		usleep(200000);
		int status = -1;
		pid_t r = waitpid(pid, &status, WNOHANG);
		printf("killed: wait=%s status %#x\n", r == pid ? "child" : "none", status);
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
		request = PT_ATTACH;
	}
	printf("END\n");
	return 0;
}
