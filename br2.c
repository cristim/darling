#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

extern void *objc_getClass(const char *name);
extern void *object_getClass(void *object);
extern void *class_getSuperclass(void *cls);

typedef uint64_t (*fn3)(void *, void *, void *);

#define SIZE 64

/* 64 bytes that end at an inaccessible page */
static unsigned char *guarded(int fill) {
	long page = sysconf(_SC_PAGESIZE);
	unsigned char *m = mmap(NULL, 2 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
	mprotect(m + page, page, PROT_NONE);
	memset(m + page - SIZE, fill, SIZE);
	return m + page - SIZE;
}

static uint64_t changed(const unsigned char *b, int fill) {
	uint64_t mask = 0;
	for (int i = 0; i < SIZE; i++)
		if (b[i] != fill) mask |= 1ull << i;
	return mask;
}

/* In a child of its own, so that a value that is no object is an answer too. Prints no text of the object. */
static void kind(void *value) {
	if (!value) {
		printf("SY     value nil\n");
		return;
	}
	fflush(stdout);
	pid_t p = fork();
	if (p == 0) {
		alarm(10);
		void *error = objc_getClass("NSError");
		for (void *c = object_getClass(value); c; c = class_getSuperclass(c))
			if (c == error) _exit(10);
		_exit(11);
	}
	int st = 0;
	waitpid(p, &st, 0);
	printf("SY     value non-nil, NSError %d, other object %d, check signal %d\n", WIFEXITED(st) && WEXITSTATUS(st) == 10,
		WIFEXITED(st) && WEXITSTATUS(st) == 11, WIFSIGNALED(st) ? WTERMSIG(st) : 0);
}

/* nil: bit n set passes NULL as argument n */
static void call(fn3 f, int fill, int nil) {
	unsigned char *b[3];
	void *a[3];
	for (int i = 0; i < 3; i++) {
		b[i] = guarded(fill);
		a[i] = (nil >> i) & 1 ? NULL : b[i];
	}
	uint64_t r = f(a[0], a[1], a[2]);
	printf("SY   return 0x%llx\n", (unsigned long long)r);
	for (int i = 0; i < 3; i++) {
		if (!a[i]) continue;
		uint64_t mask = changed(b[i], fill);
		printf("SY   arg %d written mask 0x%llx\n", i + 1, (unsigned long long)mask);
		if (mask == 1)
			printf("SY     byte %u\n", b[i][0]);
		/* a pointer: all 8 bytes, except those that happen to equal the fill */
		if (__builtin_popcountll(mask) >= 6 && !(mask & ~0xffull)) {
			uintptr_t v;
			memcpy(&v, b[i], sizeof v);
			kind((void *)v);
		}
	}
}

int main(void) {
	void *h = dlopen("/System/Library/PrivateFrameworks/CloudDocs.framework/CloudDocs", RTLD_NOW);
	fn3 f = h ? (fn3)dlsym(h, "BRLoggedInUserHasManagedAppleID") : NULL;
	printf("SY found %d\n", f != NULL);
	if (!f) return 1;
	const int fills[] = {0x5a, 0xa5};
	const int nils[] = {0, 1, 2, 4, 3, 7};
	for (unsigned i = 0; i < 2; i++)
		for (unsigned j = 0; j < sizeof nils / sizeof *nils; j++) {
			printf("SY case fill 0x%x nil-mask %d\n", fills[i], nils[j]);
			fflush(stdout);
			pid_t p = fork();
			if (p == 0) {
				alarm(30);
				call(f, fills[i], nils[j]);
				fflush(stdout);
				_exit(0);
			}
			int st = 0;
			waitpid(p, &st, 0);
			printf("SY   exit %d signal %d\n", WIFEXITED(st) ? WEXITSTATUS(st) : -1, WIFSIGNALED(st) ? WTERMSIG(st) : 0);
		}
	return 0;
}
