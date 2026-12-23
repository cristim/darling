// CFLAGS:
// What do the madvise() advices answer for a range with an unmapped page? Public API, black-box output only.
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
int main(void)
{
	const struct { int advice; const char *name; } all[] = {
		{ MADV_NORMAL, "NORMAL" }, { MADV_RANDOM, "RANDOM" }, { MADV_SEQUENTIAL, "SEQUENTIAL" }, { MADV_WILLNEED, "WILLNEED" },
		{ MADV_DONTNEED, "DONTNEED" }, { MADV_FREE, "FREE" }, { MADV_ZERO_WIRED_PAGES, "ZERO_WIRED_PAGES" },
		{ MADV_FREE_REUSABLE, "FREE_REUSABLE" }, { MADV_FREE_REUSE, "FREE_REUSE" }, { MADV_CAN_REUSE, "CAN_REUSE" },
	};
	const size_t page = getpagesize();
	setvbuf(stdout, NULL, _IONBF, 0);
	for (size_t i = 0; i < sizeof(all) / sizeof(all[0]); i++) {
		printf("%s:", all[i].name);
		for (int hole = -1; hole < 4; hole++) { // none, first, middle, last page, everything
			char *p = mmap(NULL, 3 * page, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
			memset(p, 1, 3 * page);
			if (hole == 3) munmap(p, 3 * page);
			else if (hole >= 0) munmap(p + hole * page, page);
			errno = 0;
			int r = madvise(p, 3 * page, all[i].advice);
			printf(" %s", r == 0 ? "ok" : errno == ENOMEM ? "ENOMEM" : errno == EINVAL ? "EINVAL" : errno == EPERM ? "EPERM" : strerror(errno));
			if (hole < 3) munmap(p, 3 * page);
		}
		printf("\n");
	}
	return 0;
}
