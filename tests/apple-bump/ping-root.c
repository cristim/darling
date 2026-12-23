// CFLAGS: -O1
// ping works for root in the guest, also when the process isn't root in Linux.
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void)
{
	int status;
	printf("uid %d", (int)getuid());
	int failed = setuid(0) != 0 || getuid() != 0;
	printf(", then %d\n", (int)getuid());
	if (failed) { puts("SKIP: can't become root"); return 77; }
	fflush(stdout);
	pid_t pid = fork();
	if (pid == 0) {
		execl("/sbin/ping", "ping", "-c", "2", "127.0.0.1", NULL);
		_exit(99);
	}
	if (pid < 0 || waitpid(pid, &status, 0) != pid) return 1;
	printf("%s: ping status %#x\n", status ? "FAIL" : "PASS", status);
	return status != 0;
}
