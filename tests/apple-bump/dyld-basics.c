// CFLAGS: -O1
// What a program needs from dyld: start-up, constructors, dlopen/dlsym/dladdr/dlclose, add-image callbacks, thread-local
// variables, fork, exec of itself, and the image list that debuggers read through task_info(). Prints the start-up time.
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/dyld_images.h>
#include <mach/mach.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <unistd.h>

static int failures;
static volatile int constructed, added;
static _Thread_local int perThread = 7;

static void expect(int ok, const char *what)
{
	printf("%s: %s\n", ok ? "PASS" : "FAIL", what);
	failures += !ok;
}

__attribute__((constructor)) static void construct(void) { constructed++; }
static void onAdd(const struct mach_header *header, intptr_t slide) { added++; }

static void *threadMain(void *result)
{
	*(int *)result = perThread == 7;
	perThread = 8;
	return NULL;
}

int main(int argc, char **argv)
{
	if (argc > 1 && strcmp(argv[1], "child") == 0) return 23;
	setvbuf(stdout, NULL, _IONBF, 0);
	expect(constructed == 1, "constructors ran once");
	expect(argc >= 1 && argv[0] != NULL && getenv("PATH") != NULL, "arguments and environment");

	char path[4096];
	uint32_t size = sizeof(path);
	expect(_NSGetExecutablePath(path, &size) == 0 && access(path, X_OK) == 0, "the executable's path");
	_dyld_register_func_for_add_image(onAdd);
	expect(added > 5 && added == (int)_dyld_image_count(), "add-image callback for each loaded image");

	Dl_info info;
	expect(dladdr((void *)&main, &info) && info.dli_fbase == _dyld_get_image_header(0), "dladdr of main");
	expect(dlsym(RTLD_DEFAULT, "malloc") == (void *)&malloc, "dlsym finds malloc");
	expect(dlsym(RTLD_DEFAULT, "no_such_symbol_here") == NULL && dlerror() != NULL, "dlsym reports a missing symbol");
	expect(dlopen("/usr/lib/no-such-library.dylib", RTLD_NOW) == NULL && dlerror() != NULL, "dlopen reports a missing library");
	void *z = dlopen("/usr/lib/libz.1.dylib", RTLD_NOW);
	const char *(*version)(void) = z ? (const char *(*)(void))dlsym(z, "zlibVersion") : NULL;
	expect(version != NULL && version()[0] == '1', "a library opened at run time");
	expect(z != NULL && dlclose(z) == 0, "dlclose");

	pthread_t thread;
	int fresh = 0;
	pthread_create(&thread, NULL, threadMain, &fresh);
	pthread_join(thread, NULL);
	expect(fresh && perThread == 7, "thread-local variables");

	int status = 0;
	pid_t pid = fork();
	if (pid == 0) _exit(dlopen("/usr/lib/libbz2.1.0.dylib", RTLD_NOW) != NULL && perThread == 7 ? 5 : 6);
	expect(waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 5, "dlopen after fork");

	struct task_dyld_info dyld = {0};
	mach_msg_type_number_t count = TASK_DYLD_INFO_COUNT;
	kern_return_t kr = task_info(mach_task_self(), TASK_DYLD_INFO, (task_info_t)&dyld, &count);
	const struct dyld_all_image_infos *all = (const void *)dyld.all_image_info_addr;
	expect(kr == KERN_SUCCESS && all != NULL && all->version >= 15 && all->infoArrayCount > 5 && all->libSystemInitialized,
	       "task_info gives the image list");

	struct timeval start, end;
	int ok = 1;
	gettimeofday(&start, NULL);
	for (int i = 0; i < 100; i++) {
		pid = fork();
		if (pid == 0) {
			execl(path, path, "child", (char *)NULL);
			_exit(1);
		}
		ok &= waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 23;
	}
	gettimeofday(&end, NULL);
	expect(ok, "100 starts");
	printf("%.2f ms per start\n", ((end.tv_sec - start.tv_sec) * 1e6 + (end.tv_usec - start.tv_usec)) / 1e5);
	printf("%d failures\n", failures);
	return failures != 0;
}
