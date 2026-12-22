// the real close.c/dup.c/dup2.c over the real libkqueue: one case per run (argv[1]); 0 good, 1 bad, 2 setup failure
#define _GNU_SOURCE
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/epoll.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>
#include <sys/event.h>
int kqueue_impl(void);
int kevent_impl(int, const struct kevent *, int, struct kevent *, int, const struct timespec *);
long sys_close_nocancel(int); long sys_dup(int); long sys_dup2(int, int);
void kqueue_atfork(void);
void kqueue_prefork(void);
void kqueue_postfork(_Bool child);
#define NEED(c) do { if (!(c)) { printf("setup: %s (%s)\n", #c, strerror(errno)); _exit(2); } } while (0)
static int change(int kq, int fd, int flags) { struct kevent k; EV_SET(&k, fd, EVFILT_READ, flags, 0, 0, NULL); return kevent_impl(kq, &k, 1, NULL, 0, NULL); }
static int pause_next, paused, go;
int __real_epoll_wait(int, struct epoll_event *, int, int);
int __wrap_epoll_wait(int fd, struct epoll_event *e, int n, int t) {
	if (__atomic_exchange_n(&pause_next, 0, 5)) { __atomic_store_n(&paused, 1, 5); while (!__atomic_load_n(&go, 5)) usleep(1000); }
	return __real_epoll_wait(fd, e, n, t);
}
static int number, got, ident, err;
int kevent64_impl(int, const struct kevent64_s *, int, struct kevent64_s *, int, unsigned int, const struct timespec *);
static struct kevent64_s copied; /* written under the kqueue's lock; kevent() would convert it only after returning */
static void *wait_once(void *u) { struct timespec t = {1, 0}; got = kevent64_impl(number, NULL, 0, &copied, 1, 0, &t); err = got < 0 ? errno : 0; ident = got > 0 ? (int)copied.ident : -1; return NULL; }
static int stop, errors;
static void *wait_loop(void *u) { struct kevent e; struct timespec t = {0, 1000000}; while (!__atomic_load_n(&stop, 5)) if (kevent_impl(number, NULL, 0, &e, 1, &t) < 0) __atomic_add_fetch(&errors, 1, 5); return NULL; }
static int count(void) { DIR *d = opendir("/proc/self/fd"); int n = 0; NEED(d); while (readdir(d)) n++; closedir(d); return n; }
int main(int argc, char **argv) {
	const char *c = argv[1];
	int p[2], q[2];
	signal(SIGPIPE, SIG_IGN);
	if (!strcmp(c, "paused")) {
		int kq = kqueue_impl(), d; pthread_t t;
		NEED(kq >= 0 && !pipe(p) && !pipe(q) && !change(kq, p[0], EV_ADD));
		d = sys_dup(kq); NEED(d >= 0 && write(p[1], "x", 1) == 1);
		number = d; pause_next = 1; NEED(!pthread_create(&t, 0, wait_once, 0));
		while (!__atomic_load_n(&paused, 5)) usleep(1000);
		NEED(!sys_close_nocancel(kq));
		int other = kqueue_impl(); NEED(other == kq && !change(other, q[0], EV_ADD) && write(q[1], "y", 1) == 1);
		__atomic_store_n(&go, 1, 5); pthread_join(t, 0);
		printf("kevent on the duplicate: %d, ident %d (watched %d, other kqueue %d) %s\n", got, ident, p[0], q[0], err ? strerror(err) : "");
		return !(got == 1 && ident == p[0]);
	}
	if (!strcmp(c, "threads")) {
		int rounds = atoi(argv[2]);
		for (int r = 0; r < rounds; r++) {
			int kq = kqueue_impl(), d; pthread_t t, u;
			NEED(kq >= 0); d = sys_dup(kq); NEED(d >= 0);
			number = d; stop = 0;
			NEED(!pthread_create(&t, 0, wait_loop, 0) && !pthread_create(&u, 0, wait_loop, 0));
			usleep(200); NEED(!sys_close_nocancel(kq)); usleep(500);
			__atomic_store_n(&stop, 1, 5); pthread_join(t, 0); pthread_join(u, 0);
			sys_close_nocancel(d);
		}
		printf("%d kevent() errors in %d rounds\n", errors, rounds);
		return errors != 0;
	}
	if (!strcmp(c, "pipe")) { /* dup2() over the only number, then the last reader closes */
		int kq = kqueue_impl(); NEED(kq >= 0 && !pipe(p) && !pipe(q) && !change(kq, p[0], EV_ADD));
		NEED(sys_dup2(q[0], kq) == kq); NEED(!sys_close_nocancel(p[0]));
		long w = write(p[1], "x", 1); printf("write to the pipe: %ld %s\n", w, w < 0 ? strerror(errno) : ""); return !(w < 0 && errno == EPIPE);
	}
	if (!strcmp(c, "limit")) {
		struct rlimit l; NEED(!getrlimit(RLIMIT_NOFILE, &l)); l.rlim_cur = 500; NEED(!setrlimit(RLIMIT_NOFILE, &l));
		int before = count(), kq = kqueue_impl(), d = sys_dup(kq); NEED(kq >= 0 && d >= 0);
		NEED(!sys_close_nocancel(kq)); int open1 = fcntl(kq, F_GETFD) >= 0;
		sys_close_nocancel(d); int left = count() - before; printf("original still open %d, descriptors left %d\n", open1, left); return open1 || left;
	}
	if (!strcmp(c, "fork")) {
		int before = count(), kq = kqueue_impl(), d; NEED(kq >= 0 && !pipe(p) && !change(kq, p[0], EV_ADD)); d = sys_dup(kq); NEED(d >= 0);
		fflush(stdout); pid_t child = fork(); NEED(child >= 0);
		if (!child) { kqueue_atfork(); int n = (fcntl(kq, F_GETFD) >= 0) + (fcntl(d, F_GETFD) >= 0); int left = count() - before - 2; printf("child: numbers open %d, other descriptors left %d\n", n, left); fflush(stdout); _exit(n || left); }
		int st; NEED(waitpid(child, &st, 0) == child);
		struct kevent e; struct timespec t = {1, 0}; NEED(write(p[1], "x", 1) == 1);
		return !(st == 0 && kevent_impl(d, NULL, 0, &e, 1, &t) == 1);
	}
	if (!strcmp(c, "held") || !strcmp(c, "prefork") || !strcmp(c, "forkheld")) { /* a kevent() holds a kqueue with no number left */
		int before = count(), kq = kqueue_impl(); pthread_t t;
		NEED(kq >= 0 && !pipe(p) && !change(kq, p[0], EV_ADD));
		number = kq; pause_next = 1; NEED(!pthread_create(&t, 0, wait_once, 0));
		while (!__atomic_load_n(&paused, 5)) usleep(1000);
		NEED(!sys_close_nocancel(kq));
		if (!strcmp(c, "held")) {
			NEED(!sys_close_nocancel(p[0]));
			long w = write(p[1], "x", 1); int e = w < 0 ? errno : 0;
			NEED(!pipe(q));
			__atomic_store_n(&go, 1, 5); pthread_join(t, 0);
			sys_close_nocancel(q[0]); sys_close_nocancel(q[1]);
			printf("write to the closed pipe: %ld %s, the waiter got %d\n", w, e ? strerror(e) : "", got);
			return !(w < 0 && e == EPIPE && got == 0);
		}
		if (!strcmp(c, "prefork")) {
			NEED(write(p[1], "x", 1) == 1);
			kqueue_prefork(); __atomic_store_n(&go, 1, 5); usleep(200000);
			/* the waiter copies the event out under the kqueue's lock; it cannot return either way, as it then takes kq_mtx */
			int early = __atomic_load_n(&copied.ident, 5) != 0;
			kqueue_postfork(0); pthread_join(t, 0);
			printf("waiter copied its event out while the fork held every kqueue: %d, then got %d\n", early, got);
			return !(!early && got == 1);
		}
		fflush(stdout); kqueue_prefork(); pid_t child = fork(); NEED(child >= 0);
		if (!child) { kqueue_postfork(1); kqueue_atfork(); int left = count() - before - 2; printf("child: descriptors of the held kqueue left %d\n", left); fflush(stdout); _exit(left != 0); }
		kqueue_postfork(0); __atomic_store_n(&go, 1, 5); pthread_join(t, 0);
		int st; NEED(waitpid(child, &st, 0) == child); return st != 0;
	}
	if (!strcmp(c, "rawclose")) { /* the number is closed past kqueue_close() and handed out again */
		int before = count(), kq = kqueue_impl(); NEED(kq >= 0 && !close(kq));
		int again = kqueue_impl(); NEED(again == kq);
		NEED(!sys_close_nocancel(again)); int left = count() - before;
		NEED(!pipe(q)); sys_close_nocancel(q[0]); sys_close_nocancel(q[1]);
		printf("descriptors left %d\n", left); return left != 0;
	}
	return 2;
}
