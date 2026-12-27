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
	return 0;
}
