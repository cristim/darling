// Prints the registers and the frames of a crash (arm64), then lets it happen again.
#include <dlfcn.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ucontext.h>

static void crash_where(const char *what, uintptr_t address)
{
	Dl_info info = {0};
	if (dladdr((void *)address, &info) && info.dli_fname != NULL)
		fprintf(stderr, "  %s %#lx %s+%#lx (%s)\n", what, address, info.dli_fname, address - (uintptr_t)info.dli_fbase,
			info.dli_sname != NULL ? info.dli_sname : "?");
	else
		fprintf(stderr, "  %s %#lx\n", what, address);
}

static void crash_report(int number, siginfo_t *info, void *context)
{
#if defined(__arm64__)
	ucontext_t *uc = context;
	uintptr_t *x = (uintptr_t *)uc->uc_mcontext->__ss.__x;
	fprintf(stderr, "CRASH signal %d code %d fault address %p sp %#lx\n", number, info->si_code, info->si_addr, (uintptr_t)uc->uc_mcontext->__ss.__sp);
	for (int i = 0; i < 29; i++)
		fprintf(stderr, "%s x%d=%#lx%s", i % 4 ? "" : " ", i, x[i], i % 4 == 3 || i == 28 ? "\n" : "");
	crash_where("pc", uc->uc_mcontext->__ss.__pc);
	crash_where("lr", uc->uc_mcontext->__ss.__lr);
	uintptr_t *frame = (uintptr_t *)uc->uc_mcontext->__ss.__fp;
	for (int i = 0; i < 40 && frame != NULL && ((uintptr_t)frame & 7) == 0; i++) {
		crash_where("frame", frame[1]);
		if ((uintptr_t *)frame[0] <= frame)
			break;
		frame = (uintptr_t *)frame[0];
	}
#endif
	fflush(stderr);
	signal(number, SIG_DFL);
}

__attribute__((constructor)) static void crash_install(void)
{
	static char stack[256 * 1024];
	stack_t alternate = { .ss_sp = stack, .ss_size = sizeof stack };
	sigaltstack(&alternate, NULL);
	struct sigaction action = { .sa_sigaction = crash_report, .sa_flags = SA_SIGINFO | SA_ONSTACK };
	sigaction(SIGSEGV, &action, NULL);
	sigaction(SIGBUS, &action, NULL);
	sigaction(SIGABRT, &action, NULL);
	sigaction(SIGTRAP, &action, NULL);
	sigaction(SIGILL, &action, NULL);
	setvbuf(stdout, NULL, _IONBF, 0);
}
