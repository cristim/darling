// CFLAGS: -arch i386
// darling#1428: an i386 program sometimes does not start ("Failed to allocate stack of N bytes: 17"). Starts itself many times.
#include <spawn.h>
#include <stdio.h>
#include <sys/wait.h>
extern char **environ;
int main(int argc, char **argv)
{
	int bad = 0, runs = 400;
	if (argc > 1)
		return 42;
	for (int i = 0; i < runs; i++) {
		char *args[] = { argv[0], "child", NULL };
		pid_t pid;
		int status = 0, error = posix_spawn(&pid, argv[0], NULL, NULL, args, environ);
		if (error == 0)
			waitpid(pid, &status, 0);
		if (error != 0 || !WIFEXITED(status) || WEXITSTATUS(status) != 42) {
			bad++;
			printf("run %d: spawn error %d, status 0x%x\n", i, error, status);
			fflush(stdout);
		}
	}
	printf("RESULT 1428: %s: %d of %d starts failed, %zu-bit\n", bad ? "reproduced" : "not reproduced", bad, runs, 8 * sizeof(void *));
	return bad != 0;
}
