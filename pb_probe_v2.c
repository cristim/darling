#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

static char g_dir[1024];
static FSRef g_dirRef, g_fileRef, g_pfRef, g_pdRef;
static UniChar g_dummy[] = { 'd' };
static UniChar g_name256[256];
static UniChar g_fileSlash[] = { 'p', '/', 'f' };
static UniChar g_dirSlash[] = { 'p', '/', 'd' };
static UniChar g_colon[] = { 'p', ':', 'x' };
static UniChar g_missing[] = { 'n', 'o' };
static UniChar g_dots[] = { '.', '.' };

static void run_isolated(const char *label, void (*fn)(void))
{
	fflush(stdout);
	pid_t pid = fork();
	if (pid < 0) {
		printf("%s: fork failed\n", label);
		return;
	}
	if (pid == 0) {
		struct rlimit rl = { 0, 0 };
		setrlimit(RLIMIT_CORE, &rl);
		setvbuf(stdout, NULL, _IONBF, 0);
		fn();
		_exit(0);
	}
	int status = 0;
	if (waitpid(pid, &status, 0) < 0) {
		printf("%s: waitpid failed\n", label);
		return;
	}
	if (WIFSIGNALED(status))
		printf("%s: CRASH SIGNAL %d\n", label, WTERMSIG(status));
	else if (WIFEXITED(status) && WEXITSTATUS(status) != 0)
		printf("%s: EXIT %d\n", label, WEXITSTATUS(status));
}

static int has_name(const FSRef *ref, const char *expected)
{
	HFSUniStr255 name;
	UniChar chars[32];
	size_t i, length = strlen(expected);
	if (FSGetCatalogInfo(ref, kFSCatInfoNone, NULL, &name, NULL, NULL) != noErr || name.length != length)
		return 0;
	for (i = 0; i < length; i++)
		chars[i] = expected[i];
	return memcmp(name.unicode, chars, length * sizeof(UniChar)) == 0;
}

static void t_pb_dir_null(void)
{
	OSErr err = PBCreateDirectoryUnicodeSync(NULL);
	printf("PBCreateDirectoryUnicodeSync(NULL): err=%d\n", (int) err);
}
static void t_pb_file_null(void)
{
	OSErr err = PBCreateFileUnicodeSync(NULL);
	printf("PBCreateFileUnicodeSync(NULL): err=%d\n", (int) err);
}
static void t_pb_make_null(void)
{
	OSErr err = PBMakeFSRefUnicodeSync(NULL);
	printf("PBMakeFSRefUnicodeSync(NULL): err=%d\n", (int) err);
}

static void t_fs_dir_parent_null(void)
{
	FSRef out;
	UInt32 id = 0x77777;
	OSErr err = FSCreateDirectoryUnicode(NULL, 1, g_dummy, kFSCatInfoNone, NULL, &out, NULL, &id);
	printf("FSCreateDirectoryUnicode(parent=NULL): err=%d outDirID=0x%x\n", (int) err, (unsigned) id);
}
static void t_fs_dir_len0_null(void)
{
	FSRef out;
	UInt32 id = 0x77777;
	OSErr err = FSCreateDirectoryUnicode(&g_dirRef, 0, NULL, kFSCatInfoNone, NULL, &out, NULL, &id);
	printf("FSCreateDirectoryUnicode(len=0,name=NULL): err=%d outDirID=0x%x\n", (int) err, (unsigned) id);
}
static void t_fs_dir_len0_dummy(void)
{
	FSRef out;
	UInt32 id = 0x77777;
	OSErr err = FSCreateDirectoryUnicode(&g_dirRef, 0, g_dummy, kFSCatInfoNone, NULL, &out, NULL, &id);
	printf("FSCreateDirectoryUnicode(len=0,name=dummy): err=%d outDirID=0x%x\n", (int) err, (unsigned) id);
}
static void t_fs_dir_len256(void)
{
	FSRef out;
	UInt32 id = 0x77777;
	OSErr err = FSCreateDirectoryUnicode(&g_dirRef, 256, g_name256, kFSCatInfoNone, NULL, &out, NULL, &id);
	printf("FSCreateDirectoryUnicode(len=256): err=%d outDirID=0x%x\n", (int) err, (unsigned) id);
}
static void t_fs_dir_parent_file(void)
{
	FSRef out;
	UInt32 id = 0x77777;
	OSErr err = FSCreateDirectoryUnicode(&g_fileRef, 2, g_missing, kFSCatInfoNone, NULL, &out, NULL, &id);
	printf("FSCreateDirectoryUnicode(parent=file): err=%d outDirID=0x%x\n", (int) err, (unsigned) id);
}

static void t_pb_file_cases(void)
{
	FSRefParam pb;
	FSRef out;
	char path[1024];
	OSErr err;

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = &g_pfRef;
	err = PBCreateFileUnicodeSync(&pb);
	snprintf(path, sizeof(path), "%s/p:f", g_dir);
	printf("PBCreateFileUnicodeSync(p/f): err=%d ioResult=%d access_pf=%d has_name=%d\n",
	       (int) err, (int) pb.ioResult, access(path, F_OK), has_name(&g_pfRef, "p/f"));

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(dup p/f): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_colon; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(p:x): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = NULL; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(ref=NULL): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 0; pb.name = NULL; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(len=0,name=NULL): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 0; pb.name = g_dummy; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(len=0,name=dummy): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_fileRef; pb.nameLength = 2; pb.name = g_missing; pb.newRef = &out;
	err = PBCreateFileUnicodeSync(&pb);
	printf("PBCreateFileUnicodeSync(ref=file): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);
}

static void t_pb_make_ref_cases(void)
{
	FSRefParam pb;
	FSRef out;
	OSErr err;

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 2; pb.name = g_missing; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(missing): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(p/f): err=%d ioResult=%d cmp=%d\n",
	       (int) err, (int) pb.ioResult, (int) FSCompareFSRefs(&g_pfRef, &out));

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_colon; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(p:x): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 2; pb.name = g_dots; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(..): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = NULL;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(newRef=NULL): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_dirRef; pb.nameLength = 0; pb.name = g_dummy; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(len=0,name=dummy): err=%d ioResult=%d cmp_dir=%d\n",
	       (int) err, (int) pb.ioResult, (int) FSCompareFSRefs(&g_dirRef, &out));

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = NULL; pb.nameLength = 3; pb.name = g_fileSlash; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(ref=NULL): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ref = &g_fileRef; pb.nameLength = 2; pb.name = g_missing; pb.newRef = &out;
	err = PBMakeFSRefUnicodeSync(&pb);
	printf("PBMakeFSRefUnicodeSync(ref=file): err=%d ioResult=%d\n", (int) err, (int) pb.ioResult);
}

static void t_pb_dir_valid_and_dup(void)
{
	FSRefParam pb;
	FSRef out;
	FSCatalogInfo info;
	char path[1024];
	OSErr err;

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_dirSlash; pb.newRef = &g_pdRef;
	err = PBCreateDirectoryUnicodeSync(&pb);
	memset(&info, 0, sizeof(info));
	OSErr ciErr = (err == noErr) ? FSGetCatalogInfo(&g_pdRef, kFSCatInfoNodeID, &info, NULL, NULL, NULL) : -1;
	snprintf(path, sizeof(path), "%s/p:d", g_dir);
	printf("PBCreateDirectoryUnicodeSync(p/d): err=%d ioResult=%d ioDirID=%d (0x%x) ciErr=%d nodeID=%u match=%d access_pd=%d has_name=%d\n",
	       (int) err, (int) pb.ioResult, (int) pb.ioDirID, (unsigned) pb.ioDirID,
	       (int) ciErr, (unsigned) info.nodeID, (int) (pb.ioDirID == (SInt32) info.nodeID),
	       access(path, F_OK), (err == noErr) ? has_name(&g_pdRef, "p/d") : -1);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_dirSlash; pb.newRef = &out;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(dup p/d): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);

	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 3; pb.name = g_colon; pb.newRef = &out;
	err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(p:x): err=%d ioResult=%d ioDirID=0x%x\n",
	       (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}

static void t_pb_dir_parent_null(void)
{
	FSRefParam pb; FSRef out;
	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = NULL; pb.nameLength = 1; pb.name = g_dummy; pb.newRef = &out;
	OSErr err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(ref=NULL): err=%d ioResult=%d ioDirID=0x%x\n", (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}
static void t_pb_dir_len0_null(void)
{
	FSRefParam pb; FSRef out;
	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 0; pb.name = NULL; pb.newRef = &out;
	OSErr err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=0,name=NULL): err=%d ioResult=%d ioDirID=0x%x\n", (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}
static void t_pb_dir_len0_dummy(void)
{
	FSRefParam pb; FSRef out;
	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 0; pb.name = g_dummy; pb.newRef = &out;
	OSErr err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=0,name=dummy): err=%d ioResult=%d ioDirID=0x%x\n", (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}
static void t_pb_dir_len256(void)
{
	FSRefParam pb; FSRef out;
	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_dirRef; pb.nameLength = 256; pb.name = g_name256; pb.newRef = &out;
	OSErr err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(len=256): err=%d ioResult=%d ioDirID=0x%x\n", (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}
static void t_pb_dir_parent_file(void)
{
	FSRefParam pb; FSRef out;
	memset(&pb, 0, sizeof(pb)); pb.ioResult = 12345; pb.ioDirID = 0x55555; pb.ref = &g_fileRef; pb.nameLength = 2; pb.name = g_missing; pb.newRef = &out;
	OSErr err = PBCreateDirectoryUnicodeSync(&pb);
	printf("PBCreateDirectoryUnicodeSync(ref=file): err=%d ioResult=%d ioDirID=0x%x\n", (int) err, (int) pb.ioResult, (unsigned) pb.ioDirID);
}

int main(void)
{
	struct rlimit rl = { 0, 0 };
	setrlimit(RLIMIT_CORE, &rl);
	setvbuf(stdout, NULL, _IOLBF, 0);

	for (int i = 0; i < 256; i++)
		g_name256[i] = 'a';

	const char *tmp = getenv("TMPDIR");
	snprintf(g_dir, sizeof(g_dir), "%s/pbv2.XXXXXX", tmp && *tmp ? tmp : "/tmp");
	if (!mkdtemp(g_dir)) {
		perror("mkdtemp");
		return 1;
	}
	Boolean isDir = false;
	FSPathMakeRef((const UInt8 *) g_dir, &g_dirRef, &isDir);
	char fpath[1024];
	snprintf(fpath, sizeof(fpath), "%s/f1", g_dir);
	close(open(fpath, O_CREAT | O_WRONLY, 0644));
	FSPathMakeRef((const UInt8 *) fpath, &g_fileRef, &isDir);

	run_isolated("PBCreateDirectoryUnicodeSync(NULL)", t_pb_dir_null);
	run_isolated("PBCreateFileUnicodeSync(NULL)", t_pb_file_null);
	run_isolated("PBMakeFSRefUnicodeSync(NULL)", t_pb_make_null);

	run_isolated("FSCreateDirectoryUnicode(parent=NULL)", t_fs_dir_parent_null);
	run_isolated("FSCreateDirectoryUnicode(len=0,name=NULL)", t_fs_dir_len0_null);
	run_isolated("FSCreateDirectoryUnicode(len=0,name=dummy)", t_fs_dir_len0_dummy);
	run_isolated("FSCreateDirectoryUnicode(len=256)", t_fs_dir_len256);
	run_isolated("FSCreateDirectoryUnicode(parent=file)", t_fs_dir_parent_file);

	t_pb_file_cases();
	t_pb_make_ref_cases();
	t_pb_dir_valid_and_dup();

	run_isolated("PBCreateDirectoryUnicodeSync(ref=NULL)", t_pb_dir_parent_null);
	run_isolated("PBCreateDirectoryUnicodeSync(len=0,name=NULL)", t_pb_dir_len0_null);
	run_isolated("PBCreateDirectoryUnicodeSync(len=0,name=dummy)", t_pb_dir_len0_dummy);
	run_isolated("PBCreateDirectoryUnicodeSync(len=256)", t_pb_dir_len256);
	run_isolated("PBCreateDirectoryUnicodeSync(ref=file)", t_pb_dir_parent_file);

	snprintf(fpath, sizeof(fpath), "%s/p:f", g_dir); unlink(fpath);
	snprintf(fpath, sizeof(fpath), "%s/p:d", g_dir); rmdir(fpath);
	snprintf(fpath, sizeof(fpath), "%s/f1", g_dir); unlink(fpath);
	rmdir(g_dir);
	printf("DONE\n");
	return 0;
}
