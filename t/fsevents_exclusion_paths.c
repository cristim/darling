// CFLAGS: -framework CoreFoundation -framework CoreServices -DDARLING=1
//
// FSEventStreamSetExclusionPaths: nothing is reported at or below an excluded path, also not in
// directories made later, while other paths, among them one whose name begins like the excluded
// one, still report. With file events and without. One call takes 1 to 8 paths, as macOS 26.7.3
// answered (https://github.com/cristim/darling/actions/runs/51327658278). The DARLING part states
// Darling's own choices for what was not measured.
#include <CoreServices/CoreServices.h>
#include <dispatch/dispatch.h>
#include <fcntl.h>
#include <ftw.h>
#include <limits.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int g_failures;
#define EXPECT(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static char g_top[PATH_MAX];
static pthread_mutex_t g_lock = PTHREAD_MUTEX_INITIALIZER;
static int g_sawOther, g_sawPrefix, g_sawExcluded;

static void on_alarm(int sig) { (void) sig; printf("FAIL: timed out\n"); _exit(2); }

static int remove_entry(const char* path, const struct stat* st, int type, struct FTW* ftw)
{
	(void) st; (void) type; (void) ftw;
	remove(path);
	return 0;
}

static const char* in_top(const char* name)
{
	static char path[PATH_MAX];
	snprintf(path, sizeof(path), "%s/%s", g_top, name);
	return path;
}

static void make_dir(const char* name) { EXPECT(mkdir(in_top(name), 0700) == 0); }

static void make_file(const char* name)
{
	int fd = open(in_top(name), O_CREAT | O_WRONLY, 0600);
	EXPECT(fd >= 0 && write(fd, "x", 1) == 1);
	if (fd >= 0)
		close(fd);
}

// Whether `path` is the directory `name` of the current tree or something in it.
static int is_in(const char* path, const char* name)
{
	// Its own buffer: the callback runs while the main thread uses in_top.
	char dir[PATH_MAX];
	size_t length = (size_t) snprintf(dir, sizeof(dir), "%s/%s", g_top, name);
	return strncmp(path, dir, length) == 0 && (path[length] == '\0' || path[length] == '/');
}

static void callback(ConstFSEventStreamRef stream, void* info, size_t count, void* eventPaths,
	const FSEventStreamEventFlags flags[], const FSEventStreamEventId ids[])
{
	(void) stream; (void) info; (void) flags; (void) ids;
	char** paths = (char**) eventPaths;
	pthread_mutex_lock(&g_lock);
	for (size_t i = 0; i < count; i++)
	{
		if (is_in(paths[i], "skip"))
		{
			printf("event at an excluded path: %s\n", paths[i]);
			g_sawExcluded = 1;
		}
		g_sawOther |= is_in(paths[i], "other");
		g_sawPrefix |= is_in(paths[i], "skipped");
	}
	pthread_mutex_unlock(&g_lock);
}

static CFArrayRef path_array(const char* path, int count)
{
	CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
	CFStringRef string = CFStringCreateWithCString(NULL, path, kCFStringEncodingUTF8);
	for (int i = 0; i < count; i++)
		CFArrayAppendValue(array, string);
	CFRelease(string);
	return array;
}

// Excludes `excluded` (a name in the tree) from a stream on a fresh tree and changes files.
static void run(FSEventStreamCreateFlags createFlags, const char* excluded)
{
	char template[] = "/tmp/fsevents-exclusion.XXXXXX";
	if (!mkdtemp(template) || !realpath(template, g_top))
	{
		EXPECT(!"mkdtemp");
		return;
	}
	make_dir("skip");
	make_dir("skip/deep");
	make_dir("skipped");
	make_dir("other");
	EXPECT(symlink("skip", in_top("link")) == 0);
	// Keep the events of the setup out of the stream.
	sleep(1);
	g_sawOther = g_sawPrefix = g_sawExcluded = 0;

	CFArrayRef watched = path_array(g_top, 1);
	FSEventStreamRef stream = FSEventStreamCreate(NULL, callback, NULL, watched,
		kFSEventStreamEventIdSinceNow, 0.1, createFlags);
	EXPECT(stream != NULL);
	dispatch_queue_t queue = dispatch_queue_create("test", NULL);
	FSEventStreamSetDispatchQueue(stream, queue);

	// 8 of the same path are the most that one call takes.
	CFArrayRef none = path_array(in_top("other"), 0), nine = path_array(in_top("other"), 9);
	CFArrayRef exclusions = path_array(in_top(excluded), 8);
	EXPECT(!FSEventStreamSetExclusionPaths(stream, none));
	EXPECT(!FSEventStreamSetExclusionPaths(stream, nine));
	EXPECT(FSEventStreamSetExclusionPaths(stream, exclusions));
	CFRelease(none);
	CFRelease(nine);
#ifdef DARLING
	// Refused, and the exclusion above stays.
	EXPECT(!FSEventStreamSetExclusionPaths(stream, NULL));
	EXPECT(!FSEventStreamSetExclusionPaths(NULL, exclusions));
#endif
	EXPECT(FSEventStreamStart(stream));
#ifdef DARLING
	EXPECT(!FSEventStreamSetExclusionPaths(stream, exclusions));
#endif

	make_file("skip/file");
	make_file("skip/deep/file");
	make_dir("skip/new");
	make_file("skip/new/file");
	make_file("skipped/file");
	make_file("other/file");

	int seen = 0;
	for (int i = 0; i < 100 && !seen; i++)
	{
		usleep(100000);
		pthread_mutex_lock(&g_lock);
		seen = g_sawOther && g_sawPrefix;
		pthread_mutex_unlock(&g_lock);
	}
	// Time for a late event of an excluded path.
	sleep(1);
	FSEventStreamStop(stream);
	FSEventStreamInvalidate(stream);
	FSEventStreamRelease(stream);
	dispatch_sync(queue, ^{});
	dispatch_release(queue);

	EXPECT(g_sawOther);
	EXPECT(g_sawPrefix);
	EXPECT(!g_sawExcluded);

	CFRelease(exclusions);
	CFRelease(watched);
	nftw(g_top, remove_entry, 16, FTW_DEPTH | FTW_PHYS);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, on_alarm);
	alarm(90);

	run(kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagFileEvents, "skip");
	run(kFSEventStreamCreateFlagNoDefer, "skip");
#ifdef DARLING
	// A trailing slash, and a symbolic link to the directory.
	run(kFSEventStreamCreateFlagFileEvents, "skip/");
	run(kFSEventStreamCreateFlagFileEvents, "link");
#endif

	printf(g_failures ? "FAILED\n" : "PASS\n");
	return g_failures != 0;
}
