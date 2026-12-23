// clang -o probe-R probe-R-fsevents.c -framework CoreFoundation -framework CoreServices && ./probe-R
// What FSEventStreamSetExclusionPaths answers for the cases Apple's page does not describe.
#include <CoreServices/CoreServices.h>
#include <dispatch/dispatch.h>
#include <fcntl.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static char g_top[PATH_MAX];
static const char* g_case;

static void cb(ConstFSEventStreamRef s, void* info, size_t count, void* paths,
	const FSEventStreamEventFlags flags[], const FSEventStreamEventId ids[])
{
	for (size_t i = 0; i < count; i++)
	{
		const char* p = ((char**) paths)[i];
		size_t n = strlen(g_top);
		printf("R: %s: event %s flags 0x%x\n", g_case, strncmp(p, g_top, n) ? p : p + n, (unsigned) flags[i]);
	}
}

static const char* in_top(const char* name)
{
	static char path[4][PATH_MAX];
	static int next;
	next = (next + 1) % 4;
	snprintf(path[next], PATH_MAX, "%s/%s", g_top, name);
	return path[next];
}

static void touch(const char* name)
{
	int fd = open(in_top(name), O_CREAT | O_WRONLY | O_APPEND, 0600);
	if (fd >= 0) { write(fd, "x", 1); close(fd); }
}

static CFArrayRef strings(const char* s, int count)
{
	CFMutableArrayRef a = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
	CFStringRef c = CFStringCreateWithCString(NULL, s, kCFStringEncodingUTF8);
	for (int i = 0; i < count; i++)
		CFArrayAppendValue(a, c);
	return a;
}

static FSEventStreamRef create(void)
{
	return FSEventStreamCreate(NULL, cb, NULL, strings(g_top, 1), kFSEventStreamEventIdSinceNow, 0.1,
		kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagFileEvents);
}

static void set(FSEventStreamRef s, const char* what, CFArrayRef a)
{
	printf("R: %s: %s returns %d\n", g_case, what, FSEventStreamSetExclusionPaths(s, a));
}

static void finish(FSEventStreamRef s)
{
	touch("a/b/f");
	touch("a/bc/f");
	touch("c/f");
	sleep(2);
	FSEventStreamFlushSync(s);
	FSEventStreamStop(s);
	FSEventStreamInvalidate(s);
	FSEventStreamRelease(s);
}

// One stream per case: set `first` (and `second`) before the start, then change files.
static void run(const char* name, const char* first, const char* second)
{
	g_case = name;
	FSEventStreamRef s = create();
	FSEventStreamSetDispatchQueue(s, dispatch_get_global_queue(0, 0));
	set(s, "first", strings(first, 1));
	if (second)
		set(s, "second", second[0] ? strings(second, 1) : strings(first, 0));
	FSEventStreamStart(s);
	finish(s);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(50);
	char template[] = "/tmp/probe-R.XXXXXX";
	if (!mkdtemp(template) || !realpath(template, g_top))
		return 1;
	mkdir(in_top("a"), 0700);
	mkdir(in_top("a/b"), 0700);
	mkdir(in_top("a/bc"), 0700);
	mkdir(in_top("c"), 0700);
	symlink("a/b", in_top("link"));
	chdir(g_top);
	sleep(1);

	g_case = "counts";
	FSEventStreamRef s = create();
	set(s, "empty array", strings("x", 0));
	set(s, "8 paths", strings(in_top("a/b"), 8));
	set(s, "9 paths", strings(in_top("a/b"), 9));
	FSEventStreamSetDispatchQueue(s, dispatch_get_global_queue(0, 0));
	FSEventStreamStart(s);
	g_case = "set while started";
	set(s, "a/b", strings(in_top("a/b"), 1));
	finish(s);

	run("plain", in_top("a/b"), NULL);
	run("trailing slash", in_top("a/b/"), NULL);
	run("relative", "a/b", NULL);
	run("symlink", in_top("link"), NULL);
	run("watched root", g_top, NULL);
	run("missing path", in_top("missing"), NULL);
	run("second call replaces?", in_top("a/b"), in_top("c"));
	run("empty second call", in_top("a/b"), "");

	// Last, as it may crash.
	g_case = "number element";
	int one = 1;
	CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &one);
	s = create();
	set(s, "CFNumber", CFArrayCreate(NULL, (const void**) &number, 1, &kCFTypeArrayCallBacks));
	printf("R: done, delete %s\n", g_top);

	// A NULL array came next when the first run of this program crashed.
	g_case = "NULL array";
	set(s, "NULL array", NULL);
	return 0;
}
