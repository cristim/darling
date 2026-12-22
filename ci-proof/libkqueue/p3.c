#define _GNU_SOURCE
#include <signal.h>
#include "head.h"
#include <poll.h>
#undef NEED
#define NEED(c) do { if (!(c)) { fprintf(stderr, "setup line %d: %s (%s)\n", __LINE__, #c, strerror(errno)); _exit(2); } } while (0)
#include <dirent.h>
#include <semaphore.h>
#include <sys/epoll.h>
#include <sys/resource.h>
static int hook; static sem_t in, go;
int __real_epoll_wait(int, struct epoll_event *, int, int);
int __wrap_epoll_wait(int fd, struct epoll_event *e, int n, int t) { if (__atomic_exchange_n(&hook, 0, 5)) { sem_post(&in); sem_wait(&go); } return __real_epoll_wait(fd, e, n, t); }
static int nfds(void) { int n = 0; for (int i = 0; i < 2048; i++) n += fcntl(i, F_GETFD) >= 0; return n; }
static int isopen(int fd) { return fcntl(fd, F_GETFD) >= 0; }
static int poll1(int kq) { struct kevent e; struct timespec z = {0, 0}; int n = kevent_impl(kq, NULL, 0, &e, 1, &z); return n == 1 ? (int)e.ident : n < 0 ? -errno : 0; }
static int fdup(int fd) { int d = fcntl(fd, F_DUPFD_CLOEXEC, 0); void kqueue_dup(int, int); kqueue_dup(fd, d); return d; }
struct w { int kq, n, id, err; }; static int stop;
static void *wait1(void *p) { struct w *w = p; struct kevent e; struct timespec t = {0, 300000000}; e.ident = 0; w->n = kevent_impl(w->kq, NULL, 0, &e, 1, &t); w->err = errno; w->id = e.ident; return NULL; }
static long errs, evs, ops;
static void *surv(void *p) { int kq = *(int *)p; struct kevent e; struct timespec t = {0, 1000000}; while (!__atomic_load_n(&stop, 0)) { int n = kevent_impl(kq, NULL, 0, &e, 1, &t); if (n < 0) __atomic_add_fetch(&errs, 1, 0); else __atomic_add_fetch(&evs, n, 0); } return NULL; }
static void *noise(void *p) { while (!__atomic_load_n(&stop, 0)) { int k = kqueue_impl(); int d = sys_dup(k); sys_close_nocancel(k); sys_close_nocancel(d); __atomic_add_fetch(&ops, 1, 0); } return NULL; }

static int lfd; static void *closer(void *p) { while (!__atomic_load_n(&stop, 0)) sys_close_nocancel(fcntl(lfd, F_DUPFD, 2000)); return NULL; }
int main(int argc, char **argv) {
	const char *c = argv[1]; int p[2], q[2]; NEED(!pipe(p) && !pipe(q)); struct sockaddr_in s; signal(SIGPIPE, SIG_IGN);
	if (!strcmp(c, "close-dup2-waiter")) { int a = kqueue_impl(); watch(a, p[0]); struct w w = { .kq = a }; pthread_t t; NEED(!pthread_create(&t, 0, wait1, &w)); usleep(50000);
		NEED(!sys_close_nocancel(a)); int l = listener(&s); NEED(sys_dup2(l, a) == a); usleep(50000); pthread_join(t, 0); printf("waiter returned %d; the program's file at %d is %s\n", w.n, a, isopen(a) ? "open" : "CLOSED"); return !isopen(a); }
	if (!strcmp(c, "close-dup2-race")) { pthread_t t[3]; lfd = listener(&s); for (int i = 0; i < 3; i++) NEED(!pthread_create(&t[i], 0, closer, 0)); int gone = 0; for (int r = 0; r < 20000; r++) { int a = kqueue_impl(); NEED(a >= 0); change(a, p[0], EV_ADD); sys_close_nocancel(a); NEED(sys_dup2(lfd, 900) == 900); if (sys_dup2(lfd, a) == a) { gone += !isopen(a); sys_close_nocancel(a); } } stop = 1; for (int i = 0; i < 3; i++) pthread_join(t[i], 0); printf("files lost %d\n", gone); return gone != 0; }
	if (!strcmp(c, "first-dup-window")) { sem_init(&in, 0, 0); sem_init(&go, 0, 0); int a = kqueue_impl(); watch(a, p[0]); struct w w = { .kq = a }; pthread_t t; hook = 1; NEED(!pthread_create(&t, 0, wait1, &w)); sem_wait(&in);
		int b = sys_dup(a); sys_close_nocancel(a); int n = kqueue_impl(); NEED(change(n, q[0], EV_ADD) == 0 && write(q[1], "x", 1) == 1); sem_post(&go); pthread_join(t, 0); printf("closed %d, new kqueue %d watches %d; the waiter (watching %d) returned %d, ident %d; duplicate %d\n", a, n, q[0], p[0], w.n, w.id, b); return w.n != 0; }
	if (!strcmp(c, "nested-poll")) { int a = kqueue_impl(), b = sys_dup(a), o = kqueue_impl(), e = epoll_create1(0); watch(a, p[0]); watch(o, b); struct pollfd f = { b, POLLIN }; int r0 = poll(&f, 1, 0); NEED(write(p[1], "x", 1) == 1); int r1 = poll(&f, 1, 0), n = poll1(o); sys_close_nocancel(a); f.revents = 0; NEED(change(b, p[0], EV_ADD) == 0); int r2 = poll(&f, 1, 0); printf("poll %d %d, after closing the original %d; outer reports %d (duplicate %d)\n", r0, r1, r2, n, b); return !(r0 == 0 && r1 == 1 && r2 == 1 && n == b); }
	if (!strcmp(c, "first-dup-race")) { long er = 0; for (int r = 0; r < 3000; r++) { int a = kqueue_impl(); NEED(a >= 0); watch(a, p[0]); if (!r) NEED(write(p[1], "x", 1) == 1); pthread_t t[2]; stop = 0; errs = 0; for (int i = 0; i < 2; i++) NEED(!pthread_create(&t[i], 0, surv, &a)); usleep(r % 80); int b = sys_dup(a); NEED(b >= 0); NEED(change(b, q[0], EV_ADD) == 0 && change(a, q[0], EV_DELETE) == 0); __atomic_store_n(&stop, 1, 0); for (int i = 0; i < 2; i++) pthread_join(t[i], 0); er += errs; sys_close_nocancel(a); sys_close_nocancel(b); } printf("kevent errors %ld, open fds %d\n", er, nfds()); return er != 0; }
	if (!strcmp(c, "vnode-leak")) { int k = kqueue_impl(); int f = open("/tmp", O_RDONLY); struct kevent v; EV_SET(&v, f, EVFILT_VNODE, EV_ADD, 2, 0, NULL); NEED(kevent_impl(k, &v, 1, NULL, 0, NULL) == 0); int l = listener(&s), before = nfds(); NEED(sys_dup2(l, k) == k); printf("fds %d -> %d (want two fewer)\n", before, nfds()); return nfds() != before - 2; }
	return 2;
}
