// CFLAGS:
// ps without -x, and ps -t, list a process on its terminal
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#include <util.h>
int main(void)
{
	int fd, status, n = 0;
	pid_t pid = forkpty(&fd, NULL, NULL, NULL);
	if (pid < 0) { perror("forkpty"); return 1; }
	if (pid == 0) {
		alarm(30);
		execl("/bin/sh", "sh", "-c", "echo plain; /bin/ps -o pid= ; echo by-tty; /bin/ps -t \"$(tty)\" -o pid= ; echo end", (char *)0);
		_exit(127);
	}
	static char buf[8192];
	ssize_t r;
	while (n < (int)sizeof(buf) - 1 && ((r = read(fd, buf + n, sizeof(buf) - 1 - n)) > 0 || (r < 0 && errno == EINTR)))
		n += r > 0 ? r : 0;
	waitpid(pid, &status, 0);
	printf("child %d, status %d\n%s\n", pid, status, buf);
	char *second = strstr(buf, "by-tty");
	int plain = 0, tty = 0;
	for (char *p = buf; p && *p; p = strchr(p, '\n') ? strchr(p, '\n') + 1 : NULL)
		if (atoi(p) == pid) { if (second && p > second) tty = 1; else plain = 1; }
	printf("RESULT %s plain ps %d, ps -t %d\n", plain && tty ? "PASS" : "FAIL", plain, tty);
	return !(plain && tty);
}
