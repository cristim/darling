// the real close.c/dup.c/dup2.c over the real libkqueue: one case per run (argv[1]); 0 good, 1 bad, 2 setup failure
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <sys/event.h>
int kqueue_impl(void);
int kevent_impl(int, const struct kevent *, int, struct kevent *, int, const struct timespec *);
long sys_close_nocancel(int); long sys_dup(int); long sys_dup2(int, int);
void kqueue_atfork(void);
#define NEED(c) do { if (!(c)) { printf("setup: %s (%s)\n", #c, strerror(errno)); _exit(2); } } while (0)
static int change(int kq, int fd, int flags) { struct kevent k; EV_SET(&k, fd, EVFILT_READ, flags, 0, 0, NULL); return kevent_impl(kq, &k, 1, NULL, 0, NULL); }
static void watch(int kq, int fd) { NEED(change(kq, fd, EV_ADD | EV_ENABLE | EV_CLEAR) == 0); }
static int has(int kq, int fd) { return change(kq, fd, EV_DELETE) == 0; }
static int listener(struct sockaddr_in *a) {
	socklen_t n = sizeof *a; int fd = socket(AF_INET, SOCK_STREAM, 0);
	memset(a, 0, sizeof *a); a->sin_family = AF_INET; a->sin_addr.s_addr = htonl(INADDR_LOOPBACK);
	NEED(fd >= 0 && !bind(fd, (void *)a, n) && !listen(fd, 8) && !getsockname(fd, (void *)a, &n)); return fd; }
static int reported(int kq, int fd, struct sockaddr_in *a) {
	struct kevent e; struct timespec t = {0, 300000000}; int c = socket(AF_INET, SOCK_STREAM, 0);
	NEED(!connect(c, (void *)a, sizeof *a)); int n = kevent_impl(kq, NULL, 0, &e, 1, &t); sys_close_nocancel(c);
	return n == 1 && (int)e.ident == fd; }
static int same_number(int want, struct sockaddr_in *a) { int l = listener(a); printf("listener %d, closed kqueue %d\n", l, want); NEED(l == want); return l; }
