// CFLAGS: -g -fobjc-arc -fno-omit-frame-pointer -Isrc/frameworks/UIKit/include -F/System/iOSSupport/System/Library/Frameworks -framework Foundation -framework CoreGraphics -framework QuartzCore -framework UIKit
// Diagnostic: uikit_controllers_bars_edges with a report of the first crash. An argument NAME=VALUE is put into the environment.
#include <dlfcn.h>
#include <execinfo.h>
#include <fcntl.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ucontext.h>
#include <unistd.h>

static char g_maps[4 << 20];
static char g_stack[256 << 10];

static ssize_t slurp(const char *path, char *to, size_t max)
{
	int fd = open(path, O_RDONLY);
	if (fd < 0) return -1;
	ssize_t n = 0, r;
	while (n < (ssize_t)max - 1 && (r = read(fd, to + n, max - 1 - n)) > 0) n += r;
	close(fd);
	to[n] = 0;
	return n;
}

// the line of the map that holds an address, with the offset in the file
static int where(const char *what, unsigned long a)
{
	for (char *p = g_maps; *p;) {
		char *e = strchr(p, '\n');
		unsigned long lo, hi, off; char prot[8], name[300] = "";
		if (sscanf(p, "%lx-%lx %7s %lx %*s %*s %299[^\n]", &lo, &hi, prot, &off, name) >= 4 && a >= lo && a < hi) {
			Dl_info i = {0}; dladdr((void *)a, &i);
			printf("DIAG %s %#lx %s %s + %#lx [%s]\n", what, a, prot, name, a - lo + off, i.dli_sname ?: "");
			return prot[0] == 'r';
		}
		if (!e) break;
		p = e + 1;
	}
	printf("DIAG %s %#lx not mapped\n", what, a);
	return 0;
}

static void crashed(int sig, siginfo_t *info, void *context)
{
	ucontext_t *u = context;
	if (slurp("/Volumes/SystemRoot/proc/self/maps", g_maps, sizeof g_maps) <= 0) slurp("/proc/self/maps", g_maps, sizeof g_maps);
	printf("DIAG signal %d code %d main thread %d\n", sig, info->si_code, pthread_main_np());
	where("address", (unsigned long)info->si_addr);
#if defined(__arm64__)
	unsigned long pc = u->uc_mcontext->__ss.__pc, fp = u->uc_mcontext->__ss.__fp, sp = u->uc_mcontext->__ss.__sp;
	where("lr", u->uc_mcontext->__ss.__lr);
	for (int i = 0; i < 29; ++i) printf("DIAG x%d %#llx\n", i, u->uc_mcontext->__ss.__x[i]);
#else
	unsigned long pc = u->uc_mcontext->__ss.__rip, fp = u->uc_mcontext->__ss.__rbp, sp = u->uc_mcontext->__ss.__rsp;
#endif
	where("sp", sp);
	if (where("pc", pc)) printf("DIAG code %08x %08x\n", ((unsigned *)pc)[0], ((unsigned *)pc)[1]);
	for (int i = 0; i < 40 && fp && !(fp & 7) && where("fp", fp); ++i) {
		unsigned long next = ((unsigned long *)fp)[0];
		where("caller", ((unsigned long *)fp)[1]);
		if (next <= fp) break;
		fp = next;
	}
	fflush(stdout);
	_exit(77);
}

__attribute__((constructor)) static void report_crashes(int argc, char **argv)
{
	if (argc > 1 && strchr(argv[1], '=')) {
		char *arguments[] = { argv[0], NULL };
		putenv(argv[1]);
		execv(argv[0], arguments);
		perror("execv");
	}
	char cpu[4096];
	setvbuf(stdout, NULL, _IOLBF, 0);
	printf("DIAG page size %d GALLIUM_DRIVER %s LP_NATIVE_VECTOR_WIDTH %s\n", getpagesize(), getenv("GALLIUM_DRIVER") ?: "-", getenv("LP_NATIVE_VECTOR_WIDTH") ?: "-");
	if (slurp("/Volumes/SystemRoot/proc/cpuinfo", cpu, sizeof cpu) > 0 && strstr(cpu, "Features")) printf("DIAG %.400s\n", strstr(cpu, "Features"));
	stack_t stack = { .ss_sp = g_stack, .ss_size = sizeof g_stack };
	sigaltstack(&stack, NULL);
	struct sigaction action = { .sa_sigaction = crashed, .sa_flags = SA_SIGINFO | SA_ONSTACK | SA_RESETHAND };
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGILL, &action, NULL); sigaction(SIGABRT, &action, NULL); sigaction(SIGTRAP, &action, NULL);
}
#include "uikit_controllers_bars_edges.m"
