#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

typedef int64_t (*fn0)(void);
typedef int64_t (*fn6)(uintptr_t, uintptr_t, uintptr_t, uintptr_t, uintptr_t, uintptr_t);

/* one page between two inaccessible ones; the buffer ends at the upper guard */
static unsigned char *guarded(int fill) {
	long page = sysconf(_SC_PAGESIZE);
	unsigned char *m = mmap(NULL, 3 * page, PROT_NONE, MAP_PRIVATE | MAP_ANON, -1, 0);
	mprotect(m + page, page, PROT_READ | PROT_WRITE);
	memset(m + page, fill, page);
	return m + page;
}

static int written(const unsigned char *b, int fill) {
	for (long i = 0; i < sysconf(_SC_PAGESIZE); i++)
		if (b[i] != fill) return 1;
	return 0;
}

static void call(void *f, int test, int arg) {
	if (test == 0) {
		int64_t r = ((fn0)f)();
		printf("SY a return 0x%llx low %u\n", (unsigned long long)r, (unsigned)(r & 0xff));
	} else if (test == 1) {
		unsigned char *x = guarded(arg), *y = guarded(arg);
		int64_t r = ((fn6)f)((uintptr_t)x, (uintptr_t)y, 0, 0, 0, 0);
		printf("SY b fill %d return low %u first written %d second written %d\n", arg, (unsigned)(r & 0xff), written(x, arg), written(y, arg));
	} else {
		int64_t r = ((fn6)f)(arg, arg + 1, arg + 2, arg + 3, arg + 4, arg + 5);
		printf("SY c from %d return 0x%llx low %u\n", arg, (unsigned long long)r, (unsigned)(r & 0xff));
	}
}

int main(void) {
	void *h = dlopen("/System/Library/PrivateFrameworks/CloudDocs.framework/CloudDocs", RTLD_NOW);
	void *f = h ? dlsym(h, "BRLoggedInUserHasManagedAppleID") : NULL;
	printf("SY found %d\n", f != NULL);
	fflush(stdout);
	if (!f) return 1;
	const int tests[][2] = {{0, 0}, {0, 0}, {1, 0}, {1, 0xaa}, {2, 1}, {2, 7}, {2, 41}};
	for (unsigned i = 0; i < sizeof tests / sizeof *tests; i++) {
		pid_t p = fork();
		if (p == 0) {
			alarm(30);
			call(f, tests[i][0], tests[i][1]);
			fflush(stdout);
			_exit(0);
		}
		int st = 0;
		waitpid(p, &st, 0);
		printf("SY child test %d arg %d exit %d signal %d\n", tests[i][0], tests[i][1], WIFEXITED(st) ? WEXITSTATUS(st) : -1, WIFSIGNALED(st) ? WTERMSIG(st) : 0);
		fflush(stdout);
	}
	return 0;
}
