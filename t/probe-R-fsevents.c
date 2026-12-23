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

static CFArrayRef number_array(void)
{
	static int one = 1;
	static const void* number;
	number = CFNumberCreate(NULL, kCFNumberIntType, &one);
	return CFArrayCreate(NULL, &number, 1, &kCFTypeArrayCallBacks);
}

// A scheduled stream, after the events of the previous case.
static FSEventStreamRef begin(void)
{
	sleep(1);
	FSEventStreamRef s = create();
	FSEventStreamSetDispatchQueue(s, dispatch_get_global_queue(0, 0));
	return s;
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
	alarm(90);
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

	// Which refused call removes the list: one stream each.
	g_case = "a/b then 9 paths";
	s = begin();
	set(s, "a/b", strings(in_top("a/b"), 1));
	set(s, "9 paths", strings(in_top("c"), 9));
	FSEventStreamStart(s);
	finish(s);

	g_case = "started then c";
	s = begin();
	set(s, "a/b", strings(in_top("a/b"), 1));
	FSEventStreamStart(s);
	set(s, "c", strings(in_top("c"), 1));
	finish(s);

	g_case = "started then empty";
	s = begin();
	set(s, "a/b", strings(in_top("a/b"), 1));
	FSEventStreamStart(s);
	set(s, "empty array", strings("x", 0));
	finish(s);

	g_case = "a/b then CFNumber";
	s = begin();
	set(s, "a/b", strings(in_top("a/b"), 1));
	set(s, "CFNumber", number_array());
	FSEventStreamStart(s);
	finish(s);

	// The watched directory is g_top; only one of the two relative paths exists from the current one.
	chdir(in_top("a"));
	run("relative to the current directory a", "b", NULL);
	chdir(in_top("c"));
	run("relative to the watched directory, current c", "a/b", NULL);
	chdir(g_top);

	// Changes to a link itself, without and with an exclusion of it.
	for (int excluded = 0; excluded < 2; excluded++)
	{
		g_case = excluded ? "link changed, excluded" : "link changed, no exclusion";
		s = begin();
		if (excluded)
			set(s, "link", strings(in_top("link"), 1));
		FSEventStreamStart(s);
		unlink(in_top("link"));
		symlink("a/b", in_top("link"));
		finish(s);
	}

	// Last, as it may crash.
	g_case = "number element";
	s = create();
	set(s, "CFNumber", number_array());
	printf("R: done, delete %s\n", g_top);

	// A NULL array came next when the first run of this program crashed.
	g_case = "NULL array";
	set(s, "NULL array", NULL);
	return 0;
}
