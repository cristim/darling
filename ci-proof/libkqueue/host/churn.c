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
#define NEED(c) do { if (!(c)) { fprintf(stderr, "setup line " "%d", __LINE__); fprintf(stderr, ": %s (%s)\n", #c, strerror(errno)); _exit(2); } } while (0)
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
static int shared, stop;
static void *churn(void *p) { while (!__atomic_load_n(&stop, 0)) { int k = kqueue_impl(); NEED(k >= 0); change(shared, k, EV_ADD | EV_CLEAR); int j = kqueue_impl(); change(k, j, EV_ADD); change(j, shared, EV_ADD);
	if (p) sys_close_nocancel(j); sys_close_nocancel(k); if (!p) sys_close_nocancel(j); } return NULL; }
static void *waiter(void *p) { struct kevent e[4]; struct timespec t = {0, 1000000}; while (!__atomic_load_n(&stop, 0)) kevent_impl(shared, NULL, 0, e, 4, &t); return NULL; }
static void *blocked(void *p) { struct kevent e; struct timespec t = {1, 0}; kevent_impl(*(int *)p, NULL, 0, &e, 1, &t); return NULL; }
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
int main(int argc, char **argv) {
	const char *c = argv[1]; struct sockaddr_in a; int outer = kqueue_impl(), inner = kqueue_impl(); NEED(outer >= 0 && inner >= 0);
	if (!strcmp(c, "left")) { watch(outer, inner); NEED(!sys_close_nocancel(inner)); return has(outer, inner); }
	if (!strcmp(c, "reuse")) { watch(outer, inner); sys_close_nocancel(inner); int l = same_number(inner, &a); watch(outer, l); return !reported(outer, l, &a); }
	if (!strcmp(c, "author-second-half")) { watch(outer, inner); sys_close_nocancel(inner); (void)has(outer, inner); int l = same_number(inner, &a); watch(outer, l); return !reported(outer, l, &a); }
	if (!strcmp(c, "dup-other-number-kept")) { int d = sys_dup(inner); NEED(d >= 0); watch(outer, inner); watch(outer, d); sys_close_nocancel(d); int gone = !has(outer, d), kept = has(outer, inner); printf("dropped %d, other number kept %d\n", gone, kept); return !(gone && kept); }
	if (!strcmp(c, "dup-close-releases")) { int d = sys_dup(inner); NEED(d >= 0); sys_close_nocancel(d); int open = fcntl(d, F_GETFD) >= 0; long again = sys_close_nocancel(d); struct timespec z = {0, 0}; struct kevent e; int r = kevent_impl(inner, NULL, 0, &e, 1, &z); printf("closed dup still open %d, second close returns %ld, then kevent on the original returns %d (%s)\n", open, again, r, r < 0 ? strerror(errno) : "ok"); return open; }
	if (!strcmp(c, "original-close-releases")) { int d = sys_dup(inner); NEED(d >= 0); sys_close_nocancel(inner); int open = fcntl(inner, F_GETFD) >= 0; sys_close_nocancel(d); int leak = fcntl(d, F_GETFD) >= 0; printf("original still open %d, dup still open after both closes %d\n", open, leak); return open || leak; }
	if (!strcmp(c, "dup2-over-kqueue")) { int l = listener(&a); NEED(sys_dup2(l, inner) == inner); struct timespec z = {0, 0}; struct kevent e; int r = kevent_impl(inner, NULL, 0, &e, 1, &z); printf("kevent on the replaced number returns %d (%s)\n", r, r < 0 ? strerror(errno) : "ok"); return r >= 0; }
	if (!strcmp(c, "cycles")) { int x = kqueue_impl(); int s = change(inner, inner, EV_ADD); watch(outer, inner); watch(inner, x); int m = change(x, outer, EV_ADD); printf("self watch %d, cycle %d\n", s, m); sys_close_nocancel(inner); int g = !has(outer, inner); sys_close_nocancel(x); sys_close_nocancel(outer); return !g; }
	if (!strcmp(c, "blocked-waiters")) { pthread_t t, u; watch(outer, inner); NEED(!pthread_create(&t, 0, blocked, &inner) && !pthread_create(&u, 0, blocked, &outer)); usleep(100000); double s = now(); sys_close_nocancel(inner); s = now() - s; printf("close took %.3f s\n", s); pthread_join(t, 0); pthread_join(u, 0); return s > 0.5 || has(outer, inner); }
	if (!strcmp(c, "churn")) { pthread_t t[6]; shared = outer; for (long i = 0; i < 6; i++) NEED(!pthread_create(&t[i], 0, i < 4 ? churn : waiter, (void *)(i & 1))); sleep(3); __atomic_store_n(&stop, 1, 0); for (int i = 0; i < 6; i++) pthread_join(t[i], 0); int n = 0; for (int i = 0; i < 65536; i++) n += fcntl(i, F_GETFD) >= 0; printf("open at end %d\n", n); return 0; }
	if (!strcmp(c, "fork")) { int l = listener(&a); watch(outer, l); watch(outer, inner); fflush(stdout); pid_t p = fork(); NEED(p >= 0); if (!p) { kqueue_atfork(); sys_close_nocancel(inner); sys_close_nocancel(outer); _exit(0); } int st; NEED(waitpid(p, &st, 0) == p && st == 0); return !reported(outer, l, &a) || !has(outer, inner); }
	return 2;
}
