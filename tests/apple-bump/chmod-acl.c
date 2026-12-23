// CFLAGS:
// setting only an ACL, by path, leaves the mode and the owner alone
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/acl.h>
#include <sys/stat.h>
#include <unistd.h>
int main(void)
{
	char path[] = "/tmp/applebump-acl.XXXXXX";
	struct stat a, b;
	int fd = mkstemp(path);
	if (fd < 0 || fchmod(fd, 0640) != 0 || fstat(fd, &a) != 0) { perror("setup"); return 1; }
	acl_t acl = acl_init(1);
	if (!acl) { perror("acl_init"); unlink(path); return 1; }
	int r = acl_set_file(path, ACL_TYPE_EXTENDED, acl), e = errno;
	if (stat(path, &b) != 0) { perror("stat"); return 1; }
	unlink(path);
	int gone = acl_set_file(path, ACL_TYPE_EXTENDED, acl), eg = errno;
	printf("acl_set_file %d errno %d, mode %o -> %o, uid %d -> %d; missing file: %d errno %d\n", r, r ? e : 0,
		a.st_mode & 07777, b.st_mode & 07777, a.st_uid, b.st_uid, gone, gone ? eg : 0);
	int ok = r == 0 && a.st_mode == b.st_mode && a.st_uid == b.st_uid && a.st_gid == b.st_gid && gone == -1 && eg == ENOENT;
	puts(ok ? "RESULT PASS chmod-acl" : "RESULT FAIL chmod-acl");
	return !ok;
}
