/* Public API probe: FSMoveObjectSync, FSCopyObjectSync, the FSPath variants and FSNewAlias.
 * Every case runs in its own mkdtemp folder, in a forked and re-executed child.
 * Only items created by the probe are touched and reported. */
#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>
#include <dirent.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

static char root[1100];
static char long255[256], long256[257];
static ino_t srcIno, tgtIno;

static void die(const char *what)
{
	printf(" SETUP-FAILED %s\n", what);
	exit(2);
}

static void esc(const char *s)
{
	for (const unsigned char *p = (const unsigned char *)s; *p; p++) {
		if (*p > 0x20 && *p < 0x7f && *p != '\\')
			putchar(*p);
		else
			printf("\\x%02x", *p);
	}
}

/* Long runs of one letter are shortened to {letter*count}. */
static void escShort(const char *s)
{
	while (*s) {
		size_t n = 1;
		while (s[n] == s[0])
			n++;
		if (n > 16) {
			printf("{%c*%zu}", s[0], n);
		} else {
			char run[17];
			memcpy(run, s, n);
			run[n] = 0;
			esc(run);
		}
		s += n;
	}
}

static const char *rel(const char *path)
{
	size_t n = strlen(root);
	if (strncmp(path, root, n) == 0)
		return path[n] == '/' ? path + n + 1 : (path[n] ? path : ".");
	return path;
}

static const char *at(const char *r)
{
	static char buf[4][2048];
	static int i;
	i = (i + 1) % 4;
	snprintf(buf[i], sizeof buf[i], "%s/%s", root, r);
	return buf[i];
}

static void mkd(const char *r)
{
	if (mkdir(at(r), 0755) != 0)
		die("mkdir");
}

static void mkf(const char *r, const char *content)
{
	int fd = open(at(r), O_WRONLY | O_CREAT | O_EXCL, 0644);
	if (fd < 0 || write(fd, content, strlen(content)) < 0)
		die("create");
	close(fd);
}

static ino_t inoOf(const char *r)
{
	struct stat st;
	return lstat(at(r), &st) == 0 ? st.st_ino : 0;
}

static int cmp(const void *a, const void *b)
{
	return strcmp(*(char *const *)a, *(char *const *)b);
}

/* Lists everything below the case folder, names as readdir returns them. */
static void tree(const char *dir, int depth)
{
	DIR *d = opendir(dir);
	char *names[64];
	int n = 0;
	if (!d) {
		printf("<unreadable>");
		return;
	}
	struct dirent *e;
	while ((e = readdir(d)) && n < 64)
		if (strcmp(e->d_name, ".") && strcmp(e->d_name, "..") && strcmp(e->d_name, ".DS_Store"))
			names[n++] = strdup(e->d_name);
	closedir(d);
	qsort(names, n, sizeof names[0], cmp);
	for (int i = 0; i < n; i++) {
		char path[2048];
		struct stat st;
		snprintf(path, sizeof path, "%s/%s", dir, names[i]);
		if (lstat(path, &st) != 0)
			continue;
		printf(" ");
		escShort(rel(path));
		if (S_ISDIR(st.st_mode)) {
			printf("/");
			if (depth < 5)
				tree(path, depth + 1);
		} else {
			char c[32] = { 0 };
			int fd = open(path, O_RDONLY);
			if (fd >= 0) {
				if (read(fd, c, sizeof c - 1) < 0)
					c[0] = 0;
				close(fd);
			}
			printf("=");
			esc(c);
		}
	}
}

static FSRef refFor(const char *r)
{
	FSRef ref;
	OSStatus err = FSPathMakeRefWithOptions((const UInt8 *)at(r), kFSPathMakeRefDoNotFollowLeafSymlink, &ref, NULL);
	if (err != noErr)
		die("FSPathMakeRef");
	return ref;
}

static void printCF(CFStringRef s)
{
	char buf[4096];
	if (s && CFStringGetCString(s, buf, sizeof buf, kCFStringEncodingUTF8))
		escShort(rel(buf));
	else
		printf("<none>");
}

static void printUni(const HFSUniStr255 *u)
{
	CFStringRef s = CFStringCreateWithCharacters(NULL, u->unicode, u->length > 255 ? 255 : u->length);
	printCF(s);
	if (s)
		CFRelease(s);
}

static void printNamedItem(const FSRef *ref)
{
	FSRef pattern;
	memset(&pattern, 0xAA, sizeof pattern);
	printf(" | ref=");
	if (memcmp(ref, &pattern, sizeof pattern) == 0) {
		printf("untouched");
		return;
	}
	UInt8 path[2048];
	OSStatus err = FSRefMakePath(ref, path, sizeof path);
	if (err != noErr) {
		printf("unresolvable(%d)", (int)err);
		return;
	}
	struct stat st;
	const char *who = "gone";
	if (lstat((const char *)path, &st) == 0)
		who = st.st_ino == srcIno ? "source" : st.st_ino == tgtIno ? "old-target" : "other";
	escShort(rel((const char *)path));
	printf("(%s)", who);
	HFSUniStr255 name;
	if (FSGetCatalogInfo(ref, kFSCatInfoNone, NULL, &name, NULL, NULL) == noErr) {
		printf(" hfsname=");
		printUni(&name);
	}
}

static OSStatus run(int copy, const FSRef *src, const FSRef *dst, CFStringRef name, FSRef *out, OptionBits options)
{
	return copy ? FSCopyObjectSync(src, dst, name, out, options)
		    : FSMoveObjectSync(src, dst, name, out, options);
}

/* A: new names */
struct nameCase {
	const char *label, *source, *name;
};

static const struct nameCase nameCases[] = {
	{ "plain", "item", "plain" },
	{ "a/b", "item", "a/b" },
	{ "a:b", "item", "a:b" },
	{ "/lead", "item", "/lead" },
	{ ":lead", "item", ":lead" },
	{ "dotdot", "item", ".." },
	{ "dot", "item", "." },
	{ "empty", "item", "" },
	{ "len255", "item", long255 },
	{ "len256", "item", long256 },
	{ "precomposed", "item", "caf\xc3\xa9" },
	{ "decomposed", "item", "cafe\xcc\x81" },
	{ "NULL-colon-source", "so:urce", NULL },
};
#define NNAMES ((int)(sizeof nameCases / sizeof nameCases[0]))

static void caseName(int i, int copy, int wantRef)
{
	const struct nameCase *c = &nameCases[i];
	char srcRel[64];
	mkd("S");
	mkd("D");
	snprintf(srcRel, sizeof srcRel, "S/%s", c->source);
	mkf(srcRel, "src");
	srcIno = inoOf(srcRel);
	FSRef src = refFor(srcRel), dst = refFor("D"), out;
	CFStringRef name = c->name ? CFStringCreateWithCString(NULL, c->name, kCFStringEncodingUTF8) : NULL;
	if (c->name && !name)
		die("CFString");
	memset(&out, 0xAA, sizeof out);
	OSStatus err = run(copy, &src, &dst, name, wantRef ? &out : NULL, kFSFileOperationDefaultOptions);
	printf(" st=%d | tree:", (int)err);
	tree(root, 0);
	if (wantRef)
		printNamedItem(&out);
	printf("\n");
}

/* B: existing targets */
static const char *const clashLabels[] = {
	"file-over-file", "file-over-emptydir", "file-over-fulldir", "dir-over-file", "dir-over-fulldir",
	"dir-over-emptydir", "file-onto-itself", "dir-onto-itself", "dir-into-itself", "dir-into-descendant",
};
#define NCLASH ((int)(sizeof clashLabels / sizeof clashLabels[0]))

static void fullDir(const char *base, const char *tag)
{
	char r[128];
	char content[32];
	mkd(base);
	snprintf(r, sizeof r, "%s/common", base);
	snprintf(content, sizeof content, "%s-common", tag);
	mkf(r, content);
	snprintf(r, sizeof r, "%s/only%s", base, tag);
	mkf(r, tag);
}

static void caseClash(int i, int copy, OptionBits options)
{
	const char *destRel = "D";
	mkd("S");
	mkd("D");
	if (i <= 2 || i == 6) {
		mkf("S/item", "src");
	} else {
		fullDir("S/item", "S");
		mkd("S/item/sub");
	}
	if (i == 0 || i == 3)
		mkf("D/item", "tgt");
	else if (i == 1 || i == 5)
		mkd("D/item");
	else if (i == 2 || i == 4)
		fullDir("D/item", "T");
	else if (i == 6 || i == 7)
		destRel = "S";
	else
		destRel = i == 8 ? "S/item" : "S/item/sub";
	srcIno = inoOf("S/item");
	tgtIno = inoOf("D/item");
	FSRef src = refFor("S/item"), dst = refFor(destRel), out;
	memset(&out, 0xAA, sizeof out);
	OSStatus err = run(copy, &src, &dst, NULL, &out, options);
	printf(" st=%d | tree:", (int)err);
	tree(root, 0);
	printNamedItem(&out);
	printf("\n");
}

/* C: path variants */
static void casePath(const char *name, int copy)
{
	mkd("S");
	mkd("D");
	mkf("S/item", "src");
	CFStringRef s = CFStringCreateWithCString(NULL, name, kCFStringEncodingUTF8);
	char *target = NULL;
	OSStatus err = copy
		? FSPathCopyObjectSync(at("S/item"), at("D"), s, &target, kFSFileOperationDefaultOptions)
		: FSPathMoveObjectSync(at("S/item"), at("D"), s, &target, kFSFileOperationDefaultOptions);
	printf(" st=%d | tree:", (int)err);
	tree(root, 0);
	printf(" | target=");
	if (target) {
		escShort(rel(target));
		free(target);
	} else {
		printf("<null>");
	}
	printf("\n");
}

/* D: alias records */
static const char *const aliasBSD[] = {
	"In:Out",
	"caf\xc3\xa9",
	"\xe6\x97\xa5\xe6\x9c\xac\xe8\xaa\x9e\xe3\x81\xae\xe5\x90\x8d\xe5\x89\x8d",
	"a-file-name-that-is-longer-than-forty-characters",
};
#define NALIAS ((int)(sizeof aliasBSD / sizeof aliasBSD[0]))

static void findName(const UInt8 *bytes, size_t size, const char *bsd)
{
	static const struct {
		const char *label;
		CFStringEncoding enc;
	} encodings[] = {
		{ "MacRoman", kCFStringEncodingMacRoman },
		{ "UTF8", kCFStringEncodingUTF8 },
		{ "UTF16BE", kCFStringEncodingUTF16BE },
		{ "UTF16LE", kCFStringEncodingUTF16LE },
	};
	static UInt8 seen[32][600];
	CFIndex seenLen[32];
	int nseen = 0, found = 0;
	char hfs[256];
	snprintf(hfs, sizeof hfs, "%s", bsd);
	for (char *p = hfs; *p; p++)
		if (*p == ':')
			*p = '/';
	printf(" found:");
	for (int colon = 0; colon < 2; colon++) {
		for (int nfd = 0; nfd < 2; nfd++) {
			CFMutableStringRef s = CFStringCreateMutable(NULL, 0);
			CFStringAppendCString(s, colon ? bsd : hfs, kCFStringEncodingUTF8);
			CFStringNormalize(s, nfd ? kCFStringNormalizationFormD : kCFStringNormalizationFormC);
			for (int e = 0; e < 4; e++) {
				UInt8 needle[600];
				CFIndex len = 0, chars = CFStringGetLength(s);
				if (CFStringGetBytes(s, CFRangeMake(0, chars), encodings[e].enc, 0, false,
						needle, sizeof needle, &len) != chars || len == 0)
					continue;
				int dup = 0;
				for (int k = 0; k < nseen; k++)
					if (seenLen[k] == len && memcmp(seen[k], needle, len) == 0)
						dup = 1;
				if (dup)
					continue;
				memcpy(seen[nseen], needle, len);
				seenLen[nseen++] = len;
				for (size_t off = 0; off + len <= size; off++) {
					if (memcmp(bytes + off, needle, len) != 0)
						continue;
					printf(" %s/%s/%s@%zu(len-byte-before=%d)", encodings[e].label, nfd ? "NFD" : "NFC",
						colon ? "bsd-spelling" : "hfs-spelling", off, off ? bytes[off - 1] : -1);
					found = 1;
				}
			}
			CFRelease(s);
		}
	}
	if (!found)
		printf(" none");
}

static void caseAlias(int i)
{
	char r[256];
	mkd("S");
	snprintf(r, sizeof r, "S/%s", aliasBSD[i]);
	mkf(r, "src");
	FSRef ref = refFor(r);
	AliasHandle alias = NULL;
	OSErr err = FSNewAlias(NULL, &ref, &alias);
	printf(" st=%d", (int)err);
	if (err != noErr || !alias) {
		printf("\n");
		return;
	}
	HFSUniStr255 target, volume;
	CFStringRef path = NULL;
	memset(&target, 0, sizeof target);
	memset(&volume, 0, sizeof volume);
	OSStatus info = FSCopyAliasInfo(alias, &target, &volume, &path, NULL, NULL);
	printf(" info=%d targetName=", (int)info);
	printUni(&target);
	printf(" volumeName=");
	printUni(&volume);
	printf(" path=");
	printCF(path);
	size_t size = (size_t)GetAliasSize(alias);
	const UInt8 *bytes = (const UInt8 *)*alias;
	printf(" | size=%zu version=%d", size, size >= 8 ? (bytes[6] << 8) | bytes[7] : -1);
	findName(bytes, size, aliasBSD[i]);
	printf("\n");
}

/* Runs case number want when it is >= 0; otherwise returns the number of cases. */
static int cases(int want, char *label, size_t labelSize)
{
	int n = 0;
#define CASE(call, ...) do { \
		if (n == want || label) { \
			if (label && n == want) { snprintf(label, labelSize, __VA_ARGS__); return n; } \
			if (!label) { call; return n; } \
		} \
		n++; \
	} while (0)
	for (int i = 0; i < NNAMES; i++)
		for (int copy = 0; copy < 2; copy++)
			for (int wantRef = 0; wantRef < 2; wantRef++)
				CASE(caseName(i, copy, wantRef), "A %s name=%s newRef=%s", copy ? "copy" : "move",
					nameCases[i].label, wantRef ? "yes" : "NULL");
	for (int i = 0; i < NCLASH; i++)
		for (int copy = 0; copy < 2; copy++)
			for (int over = 0; over < 2; over++)
				CASE(caseClash(i, copy, over ? kFSFileOperationOverwrite : kFSFileOperationDefaultOptions),
					"B %s %s options=%s", copy ? "copy" : "move", clashLabels[i],
					over ? "overwrite" : "default");
	for (int i = 0; i < 2; i++)
		for (int copy = 0; copy < 2; copy++)
			CASE(casePath(i ? "a:b" : "a/b", copy), "C path-%s name=%s", copy ? "copy" : "move",
				i ? "a:b" : "a/b");
	for (int i = 0; i < NALIAS; i++)
		CASE(caseAlias(i), "D alias %d", i);
	return n;
}

int main(int argc, char **argv)
{
	memset(long255, 'x', 255);
	memset(long256, 'y', 256);
	setvbuf(stdout, NULL, _IONBF, 0);

	if (argc == 2) {
		char tmpl[] = "/tmp/fsprobe.XXXXXX";
		if (!mkdtemp(tmpl) || !realpath(tmpl, root))
			die("mkdtemp");
		alarm(30);
		cases(atoi(argv[1]), NULL, 0);
		return 0;
	}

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
