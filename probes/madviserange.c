// madvise() on other kinds of memory, wrapping and out-of-range addresses, other advice values. Public API, printed results only.
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
static size_t page;
static const char *call(void *p, size_t n, int advice) {
	static char b[32]; errno = 0;
	if (madvise(p, n, advice) == 0) return "ok";
	snprintf(b, sizeof b, "%s", errno == EINVAL ? "EINVAL" : errno == ENOMEM ? "ENOMEM" : errno == EPERM ? "EPERM" : errno == ENOTSUP ? "ENOTSUP" : errno == EACCES ? "EACCES" : errno == EFAULT ? "EFAULT" : strerror(errno));
	return b;
}
static int fd;
static char *map(int kind) {
	switch (kind) {
	case 0: return mmap(NULL, 3 * page, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
	case 1: return mmap(NULL, 3 * page, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED, -1, 0);
	case 2: return mmap(NULL, 3 * page, PROT_READ, MAP_ANON | MAP_PRIVATE, -1, 0);
	case 3: return mmap(NULL, 3 * page, PROT_NONE, MAP_ANON | MAP_PRIVATE, -1, 0);
	case 4: return mmap(NULL, 3 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE, fd, 0);
	default: return mmap(NULL, 3 * page, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
	}
}
int main(void) {
	const char *kinds[] = { "private", "shared", "read-only", "no access", "private file", "shared file" };
	const int advices[] = { -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 14, 99 };
	const size_t n = sizeof(advices) / sizeof(advices[0]);
	page = getpagesize(); setvbuf(stdout, NULL, _IONBF, 0);
	char name[] = "/tmp/madviserangeXXXXXX"; fd = mkstemp(name); ftruncate(fd, 3 * page); unlink(name);
	for (int k = 0; k < 6; k++) {
		printf("%s (whole, first page missing, middle, last)\n", kinds[k]);
		for (size_t i = 0; i < n; i++) {
			printf("  advice %d:", advices[i]);
			for (int hole = -1; hole < 3; hole++) {
				char *p = map(k);
				if (p == MAP_FAILED) { printf(" nomap"); continue; }
				if (hole >= 0) munmap(p + hole * page, page);
				printf(" %s", call(p, 3 * page, advices[i]));
				munmap(p, 3 * page);
			}
			printf("\n");
		}
	}
	char *p = map(0);
	printf("ranges (p,-1 | p+1,-1 | p,-page | above user space | top page | null page | p+1,0 | unmapped,0)\n");
	for (size_t i = 0; i < n; i++) {
		char *gone = map(0); munmap(gone, 3 * page);
		printf("  advice %d:", advices[i]);
		printf(" %s", call(p, (size_t)-1, advices[i])); printf(" %s", call(p + 1, (size_t)-1, advices[i])); printf(" %s", call(p, -page, advices[i]));
		printf(" %s", call((void *)0x800000000000ull, page, advices[i])); printf(" %s", call((void *)-(uintptr_t)page, page, advices[i])); printf(" %s", call(NULL, page, advices[i]));
		printf(" %s", call(p + 1, 0, advices[i])); printf(" %s\n", call(gone, 0, advices[i]));
	}
	puts("END"); return 0;
}
