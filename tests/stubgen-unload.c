// Test only: a placeholder library that is unloaded twice with the log on must not break the exit dump.
// CFLAGS: -I src/libdarlingstubs/include
#include <darling-stubs.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

static int child(void)
{
	alarm(20);
	for (int i = 0; i < 2; i++) {
		void *h = dlopen("/usr/lib/libfakelink.dylib", RTLD_NOW);
		long (*f)(void) = h ? (long (*)(void))dlsym(h, "fakelink_get_property") : NULL;
		if (!f) { puts(dlerror()); return 2; }
		for (int k = 0; k < 5; k++) f();
		dlclose(h);
	}
	return 0;
}

int main(int argc, char **argv)
{
	static char text[1 << 18];
	char path[512];
	int st = 0;
	if (argc == 2) return child();
	const char *b = strrchr(argv[0], '/');
	snprintf(path, sizeof(path), DARLING_STUBS_LOG_DIR "%s.log", b ? b + 1 : argv[0]);
	mkdir(DARLING_STUBS_ROOT "/private/var/log/darling-stubs", 0755);
	unlink(path);
	pid_t p = fork();
	if (p == 0) { setenv("DARLING_STUBS", "1", 1); execl(argv[0], argv[0], "child", (char *)NULL); _exit(127); }
	waitpid(p, &st, 0);
	FILE *fp = fopen(path, "r");
	if (fp) { fread(text, 1, sizeof(text) - 1, fp); fclose(fp); }
	int ok = WIFEXITED(st) && WEXITSTATUS(st) == 0 && strstr(text, "exit label=") && strstr(text, "calls=10 ");
	printf("status 0x%x\n%s\n", st, ok ? "PASS" : "FAIL");
	return !ok;
}
