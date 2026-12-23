// Is CGDisplayFadeOperationInProgress about any process of the session, and does it end with the interval?
#include <ApplicationServices/ApplicationServices.h>
#include <spawn.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ;
static void child(char *self) { char *a[] = { self, "child", NULL }; pid_t p; int s; if (posix_spawn(&p, self, NULL, NULL, a, environ) == 0) waitpid(p, &s, 0); }
int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IONBF, 0);
	if (argc > 1) { printf("  other process: %d\n", CGDisplayFadeOperationInProgress()); return 0; }
	CGDisplayFadeReservationToken t = 0;
	printf("nothing held: %d\n", CGDisplayFadeOperationInProgress()); child(argv[0]);
	printf("acquire for 2 s: %d\n", CGAcquireDisplayFadeReservation(2, &t));
	printf("held: %d\n", CGDisplayFadeOperationInProgress()); child(argv[0]);
	sleep(4); printf("after the interval: %d\n", CGDisplayFadeOperationInProgress()); child(argv[0]);
	printf("release: %d\n", CGReleaseDisplayFadeReservation(t)); printf("END\n"); return 0; }
