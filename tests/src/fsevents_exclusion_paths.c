// CFLAGS: -framework CoreFoundation -framework CoreServices -DDARLING=1
//
// FSEventStreamSetExclusionPaths: nothing is reported at or below an excluded path, also not in
// directories made later, while other paths, among them one whose name begins like the excluded
// one, still report. With file events and without. The return values, the replacing and removing of
// the list, symbolic links and missing paths are what macOS 26.7.3 answered
// (https://github.com/cristim/darling/actions/runs/51340712703). The DARLING part states Darling's
// own choices for what was not measured.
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

// What events were seen: at or below skip, skipped, other and link, and at out/file.
enum { SKIP = 1, SKIPPED = 2, OTHER = 4, LINK = 8, OUT_FILE = 16 };

static char g_top[PATH_MAX];
static pthread_mutex_t g_lock = PTHREAD_MUTEX_INITIALIZER;
static int g_seen;
static dispatch_queue_t g_queue;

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
		g_seen |= (is_in(paths[i], "skip") ? SKIP : 0) | (is_in(paths[i], "skipped") ? SKIPPED : 0)
			| (is_in(paths[i], "other") ? OTHER : 0) | (is_in(paths[i], "link") ? LINK : 0)
			| (is_in(paths[i], "out/file") ? OUT_FILE : 0);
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

// A stream, not yet started, on a fresh tree.
static FSEventStreamRef new_stream(FSEventStreamCreateFlags createFlags)
{
	char template[] = "/tmp/fsevents-exclusion.XXXXXX";
	if (!mkdtemp(template) || !realpath(template, g_top))
	{
		printf("FAIL: mkdtemp\n");
		exit(1);
	}
	make_dir("skip");
	make_dir("skip/deep");
	make_dir("skipped");
	make_dir("other");
	EXPECT(symlink("skip", in_top("link")) == 0);
	// Keep the events of the setup out of the stream.
	sleep(1);
	g_seen = 0;

	CFArrayRef watched = path_array(g_top, 1);
	FSEventStreamRef stream = FSEventStreamCreate(NULL, callback, NULL, watched,
		kFSEventStreamEventIdSinceNow, 0.1, createFlags);
	CFRelease(watched);
	EXPECT(stream != NULL);
	g_queue = dispatch_queue_create("test", NULL);
	FSEventStreamSetDispatchQueue(stream, g_queue);
	return stream;
}

// Passes `path` `count` times.
static Boolean exclude(FSEventStreamRef stream, const char* path, int count)
{
	CFArrayRef paths = path_array(path, count);
	Boolean accepted = FSEventStreamSetExclusionPaths(stream, paths);
	CFRelease(paths);
	return accepted;
}

// Waits for the events of `wanted`, ends the stream and returns what was seen.
static int finish(FSEventStreamRef stream, int wanted)
{
	int seen = 0;
	for (int i = 0; i < 100 && (seen & wanted) != wanted; i++)
	{
		usleep(100000);
		pthread_mutex_lock(&g_lock);
		seen = g_seen;
		pthread_mutex_unlock(&g_lock);
	}
	// Time for a late event of an excluded path.
	sleep(1);
	FSEventStreamStop(stream);
	FSEventStreamInvalidate(stream);
	FSEventStreamRelease(stream);
	dispatch_sync(g_queue, ^{});
	dispatch_release(g_queue);
	EXPECT(chdir("/") == 0);
	nftw(g_top, remove_entry, 16, FTW_DEPTH | FTW_PHYS);
	return g_seen;
}

// Excludes `excluded`, a name for the skip directory, relative to the current directory or not.
static void run(FSEventStreamCreateFlags createFlags, const char* excluded, int relative)
{
	FSEventStreamRef stream = new_stream(createFlags);
	EXPECT(chdir(g_top) == 0);

	// 8 of the same path are the most that one call takes.
	EXPECT(!exclude(stream, in_top("other"), 9));
	int one = 1;
	const void* number = CFNumberCreate(NULL, kCFNumberIntType, &one);
	CFArrayRef numbers = CFArrayCreate(NULL, &number, 1, &kCFTypeArrayCallBacks);
	EXPECT(!FSEventStreamSetExclusionPaths(stream, numbers));
	CFRelease(numbers);
	CFRelease(number);
	EXPECT(exclude(stream, relative ? excluded : in_top(excluded), 8));
#ifdef DARLING
	// Refused, and the exclusion above stays. macOS crashes on the NULL array.
	EXPECT(!FSEventStreamSetExclusionPaths(stream, NULL));
	EXPECT(!FSEventStreamSetExclusionPaths(NULL, NULL));
#endif
	EXPECT(FSEventStreamStart(stream));
#ifdef DARLING
	// A refused call on a started stream keeps the list.
	EXPECT(!exclude(stream, in_top("other"), 1));
	EXPECT(!exclude(stream, in_top("other"), 0));
#endif

	make_file("skip/file");
	make_file("skip/deep/file");
	make_dir("skip/new");
	make_file("skip/new/file");
	make_file("skipped/file");
	make_file("other/file");

	int seen = finish(stream, SKIPPED | OTHER);
	EXPECT(seen & OTHER);
	EXPECT(seen & SKIPPED);
	EXPECT(!(seen & SKIP));
}

// A later call replaces the list: what was excluded before is watched again.
static void replaced_list(void)
{
	FSEventStreamRef stream = new_stream(kFSEventStreamCreateFlagFileEvents);
	EXPECT(exclude(stream, in_top("skip"), 1));
	EXPECT(exclude(stream, in_top("other"), 1));
	EXPECT(FSEventStreamStart(stream));
	make_file("other/file");
	make_file("skip/deep/file");
	int seen = finish(stream, SKIP);
	EXPECT(seen & SKIP);
	EXPECT(!(seen & OTHER));
}

// An empty array removes the list, and so does a path that does not exist in place of it.
static void removed_list(int missing)
{
	FSEventStreamRef stream = new_stream(kFSEventStreamCreateFlagFileEvents);
	EXPECT(exclude(stream, in_top("skip"), 1));
	if (missing)
		EXPECT(exclude(stream, in_top("missing"), 1));
	else
		EXPECT(!exclude(stream, in_top("skip"), 0));
	EXPECT(FSEventStreamStart(stream));
	make_file("skip/deep/file");
	EXPECT(finish(stream, SKIP) & SKIP);
}

#ifdef DARLING
// A directory renamed out of an excluded one reports, also what changes in it afterwards.
static void renamed_out(void)
{
	FSEventStreamRef stream = new_stream(kFSEventStreamCreateFlagFileEvents);
	EXPECT(exclude(stream, in_top("skip"), 1));
	EXPECT(FSEventStreamStart(stream));
	char from[PATH_MAX];
	snprintf(from, sizeof(from), "%s", in_top("skip/deep"));
	EXPECT(rename(from, in_top("out")) == 0);
	// Time for the watch of the new directory.
	sleep(1);
	make_file("out/file");
	int seen = finish(stream, OUT_FILE);
	EXPECT(seen & OUT_FILE);
	EXPECT(!(seen & SKIP));
}

// An excluded symbolic link is itself silent too.
static void excluded_link(void)
{
	FSEventStreamRef stream = new_stream(kFSEventStreamCreateFlagFileEvents);
	EXPECT(exclude(stream, in_top("link"), 1));
	EXPECT(FSEventStreamStart(stream));
	EXPECT(unlink(in_top("link")) == 0);
	make_file("other/file");
	int seen = finish(stream, OTHER);
	EXPECT(seen & OTHER);
	EXPECT(!(seen & LINK));
}
#endif

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, on_alarm);
	alarm(90);

	run(kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagFileEvents, "skip", 0);
	run(kFSEventStreamCreateFlagNoDefer, "skip", 0);
	run(kFSEventStreamCreateFlagFileEvents, "skip/", 0);
	run(kFSEventStreamCreateFlagFileEvents, "skip", 1);
	run(kFSEventStreamCreateFlagFileEvents, "link", 0);
	replaced_list();
	removed_list(0);
	removed_list(1);
#ifdef DARLING
	renamed_out();
	excluded_link();
#endif

	printf(g_failures ? "FAILED\n" : "PASS\n");
	return g_failures != 0;
}
