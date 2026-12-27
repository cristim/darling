/* Public API probe: which metadata FSCopyObjectSync and FSPathCopyObjectSync keep.
 * Every case runs in its own mkdtemp folder, in a forked and re-executed child.
 * Only items created by the probe are touched and reported. */
#include <CoreServices/CoreServices.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <membership.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/acl.h>
#include <sys/attr.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <sys/xattr.h>
#include <time.h>
#include <unistd.h>

/* kFSFileOperationSkipSourcePermissionErrors; spelled as a number because header spellings differ */
#define SKIP_PERM ((OptionBits)2)

#define CTIME_SET 978307200  /* 2001-01-01 */
#define MTIME_SET 1009843200 /* 2002-01-01 */
#define ATIME_SET 1041379200 /* 2003-01-01 */

static char root[1100];

static void die(const char *what)
{
	printf(" SETUP-FAILED %s errno=%d\n", what, errno);
	exit(2);
}

static const char *at(const char *r)
{
	static char buf[8][2048];
	static int i;
	i = (i + 1) % 8;
	snprintf(buf[i], sizeof buf[i], "%s/%s", root, r);
	return buf[i];
}

static void mkd(const char *r)
{
	if (mkdir(at(r), 0755) != 0 || chown(at(r), (uid_t)-1, getgid()) != 0)
		die("mkdir");
}

static void mkf(const char *r)
{
	int fd = open(at(r), O_WRONLY | O_CREAT | O_EXCL, 0644);
	/* the group must be one of ours, or chmod cannot set the setgid bit */
	if (fd < 0 || write(fd, "data", 4) != 4 || fchown(fd, (uid_t)-1, getgid()) != 0)
		die("create");
	close(fd);
}

static const char *const xnames[] = { "com.apple.ResourceFork", "com.apple.FinderInfo", "user.probe",
	"com.apple.quarantine" };
static const char *const xshort[] = { "rsrc", "finfo", "userxattr", "quarantine" };
#define NX 4

struct meta {
	struct stat st;
	ssize_t xlen[NX];
	char x[NX][64];
	int acl; /* number of entries */
};

static int aclEntries(const char *path)
{
	acl_t acl = acl_get_link_np(path, ACL_TYPE_EXTENDED);
	if (!acl)
		return 0;
	acl_entry_t entry;
	int n = 0;
	for (int id = ACL_FIRST_ENTRY; acl_get_entry(acl, id, &entry) == 0; id = ACL_NEXT_ENTRY)
		n++;
	acl_free(acl);
	return n;
}

static int snapshot(const char *path, struct meta *m)
{
	memset(m, 0, sizeof *m);
	if (lstat(path, &m->st) != 0)
		return -1;
	for (int i = 0; i < NX; i++)
		m->xlen[i] = getxattr(path, xnames[i], m->x[i], sizeof m->x[i], 0, XATTR_NOFOLLOW);
	m->acl = aclEntries(path);
	return 0;
}

static void addXattrs(const char *path)
{
	unsigned char finfo[32] = { 0 };
	struct stat st;
	if (lstat(path, &st) != 0)
		die("lstat");
	if (S_ISREG(st.st_mode))
		memcpy(finfo, "TEXTttxt", 8);
	else if (S_ISLNK(st.st_mode))
		memcpy(finfo, "slnkrhap", 8);
	finfo[9] = 0x0c; /* a label colour */
	const void *value[NX] = { "resource-bytes", finfo, "user-value", "0081;00000000;probe;" };
	size_t len[NX] = { 14, sizeof finfo, 10, 20 };
	for (int i = 0; i < NX; i++)
		if (setxattr(path, xnames[i], value[i], len[i], 0, XATTR_NOFOLLOW) != 0)
			printf(" setfail:%s(%d)", xshort[i], errno);
}

static void addACL(const char *path)
{
	acl_t acl = acl_init(1);
	acl_entry_t entry;
	acl_permset_t perms;
	uuid_t me;
	if (!acl || mbr_uid_to_uuid(getuid(), me) != 0 || acl_create_entry(&acl, &entry) != 0
		|| acl_set_tag_type(entry, ACL_EXTENDED_ALLOW) != 0 || acl_set_qualifier(entry, me) != 0
		|| acl_get_permset(entry, &perms) != 0 || acl_add_perm(perms, ACL_READ_DATA) != 0
		|| acl_set_permset(entry, perms) != 0)
		die("acl");
	if (acl_set_link_np(path, ACL_TYPE_EXTENDED, acl) != 0)
		printf(" setfail:acl(%d)", errno);
	acl_free(acl);
}

static void setDates(const char *path)
{
	struct attrlist list;
	struct timespec times[3] = { { CTIME_SET, 0 }, { MTIME_SET, 0 }, { ATIME_SET, 0 } };
	memset(&list, 0, sizeof list);
	list.bitmapcount = ATTR_BIT_MAP_COUNT;
	list.commonattr = ATTR_CMN_CRTIME | ATTR_CMN_MODTIME | ATTR_CMN_ACCTIME;
	if (setattrlist(path, &list, times, sizeof times, FSOPT_NOFOLLOW) != 0)
		printf(" setfail:dates(%d)", errno);
}

static void setMode(const char *path, mode_t mode)
{
	if (lchmod(path, mode) != 0)
		printf(" setfail:mode(%d)", errno);
}

static void setFlags(const char *path, unsigned flags)
{
	if (lchflags(path, flags) != 0)
		printf(" setfail:flags(%d)", errno);
}

static void printDate(const char *label, time_t src, time_t dst)
{
	if (dst == src)
		printf(" %s=kept", label);
	else if (llabs((long long)(dst - time(NULL))) < 300)
		printf(" %s=now", label);
	else
		printf(" %s=%lld", label, (long long)dst);
}

static void compare(const struct meta *s, const char *dstPath)
{
	struct meta d;
	if (snapshot(dstPath, &d) != 0) {
		printf(" dst=missing(%d)", errno);
		return;
	}
	printf(" type=%s", S_ISDIR(d.st.st_mode) ? "dir" : S_ISLNK(d.st.st_mode) ? "link"
		: S_ISREG(d.st.st_mode) ? "file" : S_ISFIFO(d.st.st_mode) ? "fifo" : "other");
	for (int i = 0; i < NX; i++) {
		if (s->xlen[i] < 0 && d.xlen[i] < 0)
			continue;
		const char *v = s->xlen[i] < 0 ? "added" : d.xlen[i] < 0 ? "lost"
			: d.xlen[i] == s->xlen[i] && memcmp(d.x[i], s->x[i], (size_t)d.xlen[i]) == 0 ? "kept" : "changed";
		printf(" %s=%s", xshort[i], v);
		if (strcmp(v, "changed") == 0) {
			printf("[");
			for (ssize_t j = 0; j < d.xlen[i]; j++)
				printf("%02x", (unsigned char)d.x[i][j]);
			printf("]");
		}
	}
	printDate("cdate", s->st.st_birthtimespec.tv_sec, d.st.st_birthtimespec.tv_sec);
	printDate("mdate", s->st.st_mtimespec.tv_sec, d.st.st_mtimespec.tv_sec);
	printDate("adate", s->st.st_atimespec.tv_sec, d.st.st_atimespec.tv_sec);
	printf(" mode=%04o->%04o flags=0x%x->0x%x acl=%d->%d", s->st.st_mode & 07777, d.st.st_mode & 07777,
		(unsigned)s->st.st_flags, (unsigned)d.st.st_flags, s->acl, d.acl);
	printf(" gid=%s", s->st.st_gid == d.st.st_gid ? "kept" : "other");
	char names[1024];
	ssize_t n = listxattr(dstPath, names, sizeof names, XATTR_NOFOLLOW);
	printf(" dstxattrs=[");
	for (ssize_t i = 0; i < n; i += (ssize_t)strlen(names + i) + 1)
		printf("%s%s", i ? "," : "", names + i);
	printf("]");
}

static OSStatus copyItem(int pathApi, const char *src, const char *dstDir, OptionBits options)
{
	if (pathApi) {
		char *target = NULL;
		OSStatus err = FSPathCopyObjectSync(src, dstDir, NULL, &target, options);
		free(target);
		return err;
	}
	FSRef s, d, out;
	OSStatus err = FSPathMakeRefWithOptions((const UInt8 *)src, kFSPathMakeRefDoNotFollowLeafSymlink, &s, NULL);
	if (err == noErr)
		err = FSPathMakeRef((const UInt8 *)dstDir, &d, NULL);
	if (err != noErr) {
		printf(" makeref-failed");
		return err;
	}
	return FSCopyObjectSync(&s, &d, NULL, &out, options);
}

/* A: one item with metadata */
static const char *const kinds[] = { "file", "folder", "file-in-folder", "symlink" };
static const char *const variants[] = { "xattrs+dates", "xattrs+mode0400", "xattrs+uchg", "hidden", "uchg", "acl",
	"mode4755", "mode2755", "mode1755", "mode0777", "mode0000", "mode0500" };
#define NKINDS 4
#define NVARIANTS ((int)(sizeof variants / sizeof variants[0]))

static void caseMeta(int kind, int v, int pathApi)
{
	const char *name = variants[v];
	const char *subject = kind == 2 ? "S/item/inner" : "S/item";
	const char *copied = kind == 2 ? "D/item/inner" : "D/item";
	mkd("S");
	mkd("D");
	if (kind == 0) {
		mkf("S/item");
	} else if (kind == 1) {
		mkd("S/item");
		mkf("S/item/child");
	} else if (kind == 2) {
		mkd("S/item");
		mkf("S/item/inner");
	} else {
		mkf("S/target");
		if (symlink("target", at("S/item")) != 0 || lchown(at("S/item"), (uid_t)-1, getgid()) != 0)
			die("symlink");
	}
	const char *p = at(subject);
	if (strncmp(name, "xattrs", 6) == 0)
		addXattrs(p);
	if (strcmp(name, "acl") == 0)
		addACL(p);
	if (strncmp(name, "mode", 4) == 0)
		setMode(p, (mode_t)strtol(name + 4, NULL, 8));
	if (strcmp(name, "xattrs+mode0400") == 0)
		setMode(p, kind == 1 ? 0500 : 0400);
	setDates(p);
	if (strcmp(name, "hidden") == 0)
		setFlags(p, UF_HIDDEN);
	if (strstr(name, "uchg"))
		setFlags(p, UF_IMMUTABLE);
	struct meta before, targetBefore;
	if (snapshot(p, &before) != 0)
		die("snapshot");
	if (kind == 3 && snapshot(at("S/target"), &targetBefore) != 0)
		die("snapshot");
	OSStatus err = copyItem(pathApi, at("S/item"), at("D"), kFSFileOperationDefaultOptions);
	printf(" st=%d |", (int)err);
	compare(&before, at(copied));
	if (kind == 3) {
		char link[256];
		ssize_t n = readlink(at("D/item"), link, sizeof link - 1);
		link[n < 0 ? 0 : n] = 0;
		printf(" linktext=%s", link);
	}
	printf("\n");
}

/* B: hard links */
static void caseLinks(int which, int pathApi)
{
	mkd("S");
	mkd("D");
	if (which == 0) {
		mkd("S/item");
		mkf("S/item/a");
		if (link(at("S/item/a"), at("S/item/b")) != 0)
			die("link");
	} else {
		mkf("S/item");
		if (link(at("S/item"), at("S/other")) != 0)
			die("link");
	}
	OSStatus err = copyItem(pathApi, at("S/item"), at("D"), kFSFileOperationDefaultOptions);
	printf(" st=%d |", (int)err);
	struct stat a, b;
	if (which == 0) {
		if (lstat(at("D/item/a"), &a) != 0 || lstat(at("D/item/b"), &b) != 0)
			printf(" dst=missing\n");
		else
			printf(" a-b-same-inode=%d nlink=%d,%d\n", a.st_ino == b.st_ino, (int)a.st_nlink, (int)b.st_nlink);
	} else {
		struct stat o;
		if (lstat(at("D/item"), &a) != 0 || lstat(at("S/other"), &o) != 0)
			printf(" dst=missing\n");
		else
			printf(" dst-nlink=%d dst-is-source-inode=%d\n", (int)a.st_nlink, a.st_ino == o.st_ino);
	}
}

/* C: unreadable items and fifos */
static void listTree(const char *dir, const char *prefix, int depth)
{
	DIR *d = opendir(dir);
	char *names[32];
	int n = 0;
	if (!d) {
		printf(" %s<unreadable:%d>", prefix, errno);
		return;
	}
	struct dirent *e;
	while ((e = readdir(d)) && n < 32)
		if (strcmp(e->d_name, ".") && strcmp(e->d_name, "..") && strcmp(e->d_name, ".DS_Store"))
			names[n++] = strdup(e->d_name);
	closedir(d);
	for (int i = 0; i < n; i++)
		for (int j = i + 1; j < n; j++)
			if (strcmp(names[i], names[j]) > 0) {
				char *t = names[i];
				names[i] = names[j];
				names[j] = t;
			}
	for (int i = 0; i < n; i++) {
		char path[2048], label[512];
		struct stat st;
		snprintf(path, sizeof path, "%s/%s", dir, names[i]);
		snprintf(label, sizeof label, "%s%s", prefix, names[i]);
		if (lstat(path, &st) != 0) {
			printf(" %s(lstat:%d)", label, errno);
			continue;
		}
		char type = S_ISDIR(st.st_mode) ? 'd' : S_ISFIFO(st.st_mode) ? 'p' : S_ISREG(st.st_mode) ? 'f' : '?';
		printf(" %s(%c,%04o,%lld)", label, type, st.st_mode & 07777, S_ISREG(st.st_mode) ? (long long)st.st_size : 0);
		if (S_ISDIR(st.st_mode) && depth < 3) {
			strncat(label, "/", sizeof label - strlen(label) - 1);
			listTree(path, label, depth + 1);
		}
	}
}

static const char *const denied[] = { "folder-with-file0000", "folder-with-file0200", "folder-with-subfolder0000",
	"folder-with-subfolder0300", "top-file0000", "top-folder0000", "folder-with-fifo", "top-fifo" };
#define NDENIED ((int)(sizeof denied / sizeof denied[0]))
static const OptionBits optionSets[] = { 0, SKIP_PERM, kFSFileOperationSkipPreflight,
	SKIP_PERM | kFSFileOperationSkipPreflight };
#define NOPTIONS 4

static void caseDenied(int i, int o, int pathApi)
{
	mkd("S");
	mkd("D");
	if (i == 4) {
		mkf("S/item");
		setMode(at("S/item"), 0);
	} else if (i == 7) {
		if (mkfifo(at("S/item"), 0644) != 0)
			die("mkfifo");
	} else {
		/* readable files on both sides of the odd one show whether the copy goes on */
		mkd("S/item");
		mkf("S/item/a");
		mkf("S/item/z");
		if (i == 0 || i == 1) {
			mkf("S/item/m");
			setMode(at("S/item/m"), i ? 0200 : 0);
		} else if (i == 2 || i == 3) {
			mkd("S/item/m");
			mkf("S/item/m/inside");
			setMode(at("S/item/m"), i == 3 ? 0300 : 0);
		} else if (i == 5) {
			setMode(at("S/item"), 0);
		} else if (mkfifo(at("S/item/m"), 0644) != 0) {
			die("mkfifo");
		}
	}
	OSStatus err = copyItem(pathApi, at("S/item"), at("D"), optionSets[o]);
	printf(" st=%d | dst:", (int)err);
	listTree(at("D"), "", 0);
	printf("\n");
}

/* Runs case number want when it is >= 0; otherwise returns the number of cases. */
static int cases(int want, char *label, size_t labelSize)
{
	int n = 0;
#define CASE(call, ...) do { \
		if (label && n == want) { snprintf(label, labelSize, __VA_ARGS__); return n; } \
		if (!label && n == want) { call; return n; } \
		n++; \
	} while (0)
#define API (api ? "FSPathCopy" : "FSCopy")
	for (int v = 0; v < NVARIANTS; v++)
		for (int k = 0; k < NKINDS; k++)
			for (int api = 0; api < 2; api++)
				CASE(caseMeta(k, v, api), "A %s %s %s", API, kinds[k], variants[v]);
	for (int w = 0; w < 2; w++)
		for (int api = 0; api < 2; api++)
			CASE(caseLinks(w, api), "B %s %s", API, w ? "one-of-two-links" : "two-links-in-folder");
	for (int i = 0; i < NDENIED; i++)
		for (int o = 0; o < NOPTIONS; o++)
			for (int api = 0; api < 2; api++)
				CASE(caseDenied(i, o, api), "C %s %s options=0x%x", API, denied[i], (unsigned)optionSets[o]);
	return n;
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	umask(022);

	if (argc == 2) {
		char tmpl[] = "/tmp/fsprobe.XXXXXX";
		if (!mkdtemp(tmpl) || !realpath(tmpl, root) || chown(root, (uid_t)-1, getgid()) != 0)
			die("mkdtemp");
		alarm(20);
		cases(atoi(argv[1]), NULL, 0);
		return 0;
	}

	printf("uid=%d\n", (int)getuid());
	int total = cases(-1, NULL, 0);
	for (int i = 0; i < total; i++) {
		char label[160], number[16];
		cases(i, label, sizeof label);
		printf("%s |", label);
		snprintf(number, sizeof number, "%d", i);
		pid_t pid = fork();
		if (pid == 0) {
			execl(argv[0], argv[0], number, (char *)NULL);
			_exit(127);
		}
		int status = 0;
		if (pid < 0 || waitpid(pid, &status, 0) != pid)
			printf(" FORK-FAILED\n");
		else if (WIFSIGNALED(status))
			printf(" CRASH signal=%d\n", WTERMSIG(status));
		else if (WEXITSTATUS(status) != 0 && WEXITSTATUS(status) != 2)
			printf(" EXIT %d\n", WEXITSTATUS(status));
	}
	printf("cases=%d\n", total);
	return 0;
}
