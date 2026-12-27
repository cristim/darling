#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
static void try(const char* label, const char* path, unsigned flags)
{
	errno = 0;
	int r = chflags(path, flags);
	printf("%s: rc %d errno %d\n", label, r, errno);
}
int main(void)
{
	printf("root: %s\n", geteuid() == 0 ? "yes" : "no");
	try("file of another owner, flags 0", "/etc/hosts", 0);
	try("file of another owner, UF_HIDDEN", "/etc/hosts", UF_HIDDEN);
	const char* paths[] = { "/usr", "/etc/hosts" };
	for (int i = 0; i < 2; i++) {
		struct stat st;
		if (stat(paths[i], &st) != 0 || st.st_uid == geteuid())
			continue;
		printf("%s: has flags: %s, mode allows writing: %s\n", paths[i], st.st_flags ? "yes" : "no", access(paths[i], W_OK) == 0 ? "yes" : "no");
		try("  the flags it has", paths[i], st.st_flags);
		if (st.st_flags)
			try("  flags 0", paths[i], 0);
	}
	return 0;
}
