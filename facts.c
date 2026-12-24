// What macOS does with sockets that are shut down, connected UDP, peer credentials, SIGINFO and the kqueue events of all that.
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/event.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/ucred.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <unistd.h>

static const char *E(long r) { static char b[8][48]; static int i; char *p = b[i++ & 7]; if (r < 0) snprintf(p, 48, "-1 (%s)", strerror(errno)); else snprintf(p, 48, "%ld", r); return p; }
#define S(what, call) do { errno = 0; long r_ = (call); printf("  %-44s %s\n", what, E(r_)); } while (0)

static int kq;
static void reg(int fd, int flags) {
	struct kevent k[2];
	kq = kqueue();
	EV_SET(&k[0], fd, EVFILT_READ, EV_ADD | flags, 0, 0, 0);
	EV_SET(&k[1], fd, EVFILT_WRITE, EV_ADD | flags, 0, 0, 0);
	for (int i = 0; i < 2; i++) if (kevent(kq, &k[i], 1, NULL, 0, NULL) < 0) printf("  register %d: %s\n", i, strerror(errno));
}
static void ev(const char *when) {
	struct kevent k[8]; struct timespec t = {0, 200000000};
	int n = kevent(kq, NULL, 0, k, 8, &t);
	printf("  events %-30s", when);
	if (n <= 0) printf(" none");
	for (int i = 0; i < n; i++)
		printf(" %s%s%s data=%ld fflags=%u;", k[i].filter == EVFILT_READ ? "READ" : "WRITE", k[i].flags & EV_EOF ? "+EOF" : "", k[i].flags & EV_ERROR ? "+ERROR" : "",
			k[i].filter == EVFILT_READ || (k[i].flags & EV_EOF) ? (long) k[i].data : -7L, k[i].fflags);
	printf("\n");
}
static void pl(int fd) { struct pollfd p = {fd, POLLIN | POLLOUT, 0}; poll(&p, 1, 100); printf("  poll 0x%x\n", p.revents); }
static void avail(int fd) { int n = -1; ioctl(fd, FIONREAD, &n); printf("  FIONREAD %d\n", n); }
static void nb(int fd) { fcntl(fd, F_SETFL, O_NONBLOCK); }

static void tcp(int s[2], int fam) {
	struct sockaddr_in a = {.sin_len = sizeof a, .sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK)}; socklen_t l = sizeof a;
	int on = 1;
	if (fam == AF_UNIX) socketpair(AF_UNIX, SOCK_STREAM, 0, s);
	else {
		int ls = socket(AF_INET, SOCK_STREAM, 0); bind(ls, (void *) &a, l); listen(ls, 1); getsockname(ls, (void *) &a, &l);
		s[0] = socket(AF_INET, SOCK_STREAM, 0); connect(s[0], (void *) &a, l); s[1] = accept(ls, NULL, NULL); close(ls);
	}
	nb(s[0]); nb(s[1]); setsockopt(s[0], SOL_SOCKET, SO_NOSIGPIPE, &on, 4); setsockopt(s[1], SOL_SOCKET, SO_NOSIGPIPE, &on, 4);
}

static void streams(int fam, int flags) {
	int s[2]; char b[64];
	printf("== %s, %s\n", fam == AF_UNIX ? "unix stream" : "tcp", flags ? "EV_CLEAR" : "level");
	printf(" shutdown read with 5 bytes waiting\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); write(s[1], "hello", 5); ev("5 bytes"); S("shutdown(SHUT_RD)", shutdown(s[0], SHUT_RD)); ev("after"); avail(s[0]); pl(s[0]);
	S("read", read(s[0], b, 64)); S("read", read(s[0], b, 64)); S("recv MSG_PEEK", recv(s[0], b, 64, MSG_PEEK)); S("peer write", write(s[1], "again", 5)); usleep(50000); ev("peer wrote"); avail(s[0]); S("read", read(s[0], b, 64));
	S("peer write 2", write(s[1], "again", 5)); S("write", write(s[0], "x", 1)); S("peer read", read(s[1], b, 64)); S("shutdown(SHUT_RD) again", shutdown(s[0], SHUT_RD)); close(s[0]); close(s[1]); close(kq);
	printf(" shutdown read, nothing waiting\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); S("shutdown(SHUT_RD)", shutdown(s[0], SHUT_RD)); ev("after"); ev("again"); pl(s[0]); S("read", read(s[0], b, 64)); close(s[0]); close(s[1]); close(kq);
	printf(" shutdown write\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); S("shutdown(SHUT_WR)", shutdown(s[0], SHUT_WR)); ev("after"); ev("again"); pl(s[0]); S("write", write(s[0], "x", 1)); S("peer read", read(s[1], b, 64)); S("peer write", write(s[1], "abc", 3)); usleep(50000); ev("peer wrote"); S("read", read(s[0], b, 64)); close(s[0]); close(s[1]); close(kq);
	printf(" shutdown both, 5 bytes waiting\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); write(s[1], "hello", 5); ev("5 bytes"); S("shutdown(SHUT_RDWR)", shutdown(s[0], SHUT_RDWR)); ev("after"); ev("again"); pl(s[0]); S("read", read(s[0], b, 64)); close(s[0]); close(s[1]); close(kq);
	printf(" peer shuts down its write side\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); shutdown(s[1], SHUT_WR); usleep(50000); ev("after"); ev("again"); pl(s[0]); S("write", write(s[0], "x", 1)); close(s[0]); close(s[1]); close(kq);
	printf(" peer closes\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); close(s[1]); usleep(50000); ev("after"); ev("again"); pl(s[0]); S("write", write(s[0], "x", 1)); usleep(50000); ev("after a write"); S("write", write(s[0], "x", 1)); close(s[0]); close(kq);
	printf(" peer closes with unread data (reset on tcp)\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); write(s[0], "hello", 5); usleep(50000); ev("wrote"); close(s[1]); usleep(50000); ev("after"); ev("again"); pl(s[0]); S("read", read(s[0], b, 64)); close(s[0]); close(kq);
	printf(" peer writes, then reads\n");
	tcp(s, fam); reg(s[0], flags); ev("idle"); write(s[1], "hello", 5); usleep(50000); ev("5 bytes"); write(s[1], "hello", 5); usleep(50000); ev("5 more"); S("read", read(s[0], b, 64)); ev("read"); S("write", write(s[0], "x", 1)); ev("wrote"); S("peer read", read(s[1], b, 64)); usleep(50000); ev("peer read"); close(s[0]); close(s[1]); close(kq);
}

static void pipes(int flags) {
	int p[2]; char b[64]; struct kevent k;
	printf("== pipe, %s\n", flags ? "EV_CLEAR" : "level");
	signal(SIGPIPE, SIG_IGN);
	pipe(p); nb(p[1]); kq = kqueue(); EV_SET(&k, p[1], EVFILT_WRITE, EV_ADD | flags, 0, 0, 0); kevent(kq, &k, 1, NULL, 0, NULL);
	ev("idle"); close(p[0]); ev("reader closed"); ev("again"); pl(p[1]); S("write", write(p[1], "x", 1)); close(p[1]); close(kq);
	pipe(p); kq = kqueue(); EV_SET(&k, p[0], EVFILT_READ, EV_ADD | flags, 0, 0, 0); kevent(kq, &k, 1, NULL, 0, NULL);
	ev("idle"); write(p[1], "abc", 3); close(p[1]); ev("3 bytes, writer closed"); ev("again"); S("read", read(p[0], b, 64)); ev("read"); close(p[0]); close(kq);
}

static void udp(int fam) {
	int s[3]; struct sockaddr_storage a[3]; socklen_t l[3]; struct iovec io = {"x", 1}; char path[3][64];
	printf("== datagram, family %d\n", fam);
	for (int i = 0; i < 3; i++) {
		memset(&a[i], 0, sizeof a[i]); s[i] = socket(fam, SOCK_DGRAM, 0);
		if (fam == AF_INET) { struct sockaddr_in *x = (void *) &a[i]; x->sin_len = l[i] = sizeof *x; x->sin_family = fam; x->sin_addr.s_addr = htonl(INADDR_LOOPBACK); }
		if (fam == AF_INET6) { struct sockaddr_in6 *x = (void *) &a[i]; x->sin6_len = l[i] = sizeof *x; x->sin6_family = fam; x->sin6_addr = in6addr_loopback; }
		if (fam == AF_UNIX) { struct sockaddr_un *x = (void *) &a[i]; snprintf(path[i], 64, "/tmp/facts-%d-%d", getpid(), i); unlink(path[i]); x->sun_family = fam; strcpy(x->sun_path, path[i]); l[i] = x->sun_len = SUN_LEN(x); }
		if (bind(s[i], (void *) &a[i], l[i]) < 0) perror("bind"); getsockname(s[i], (void *) &a[i], &l[i]);
	}
	struct msghdr m = {.msg_iov = &io, .msg_iovlen = 1, .msg_name = &a[1], .msg_namelen = l[1]};
	S("not connected: sendto", sendto(s[0], "x", 1, 0, (void *) &a[1], l[1])); S("not connected: send", send(s[0], "x", 1, 0));
	S("connect", connect(s[0], (void *) &a[2], l[2]));
	S("sendto another address", sendto(s[0], "x", 1, 0, (void *) &a[1], l[1])); S("sendmsg another address", sendmsg(s[0], &m, 0));
	S("sendto the same address", sendto(s[0], "x", 1, 0, (void *) &a[2], l[2])); S("sendto NULL, length", sendto(s[0], "x", 1, 0, NULL, l[2])); S("sendto address, length 0", sendto(s[0], "x", 1, 0, (void *) &a[1], 0));
	m.msg_namelen = 0; S("sendmsg address, length 0", sendmsg(s[0], &m, 0)); S("send", send(s[0], "x", 1, 0)); S("sendto, bad buffer", sendto(s[0], (void *) 8, 1, 0, (void *) &a[1], l[1]));
	struct sockaddr un = {.sa_len = 16, .sa_family = AF_UNSPEC}; S("connect AF_UNSPEC", connect(s[0], &un, 16)); S("sendto another address", sendto(s[0], "x", 1, 0, (void *) &a[1], l[1]));
	S("connect twice: first", connect(s[2], (void *) &a[1], l[1])); S("connect twice: second", connect(s[2], (void *) &a[0], l[0]));
	for (int i = 0; i < 3; i++) { close(s[i]); if (fam == AF_UNIX) unlink(path[i]); }
	int t[2]; tcp(t, AF_INET); S("tcp sendto with an address", sendto(t[0], "x", 1, 0, (void *) &a[1], l[1])); close(t[0]); close(t[1]);
	tcp(t, AF_UNIX); S("unix stream sendto with an address", sendto(t[0], "x", 1, 0, (void *) &a[1], l[1])); close(t[0]); close(t[1]);
}

static void opt(int fd, const char *n, int o, size_t size) {
	unsigned char b[256]; socklen_t l = size; memset(b, 0xaa, sizeof b); errno = 0;
	int r = getsockopt(fd, SOL_LOCAL, o, b, &l), v; memcpy(&v, b, 4);
	printf("  %-16s size %-3zu %s len %u first %s\n", n, size, E(r), l, v == getpid() ? "own pid" : v == getppid() ? "parent pid" : v == (int) getuid() ? "own uid" : v == 0 ? "0" : v == (int) 0xaaaaaaaa ? "untouched" : "other");
	if (o == LOCAL_PEERCRED && r == 0 && l >= sizeof(struct xucred)) { struct xucred *x = (void *) b; printf("    version %u uid %s ngroups %s first group %s sizeof %zu\n", x->cr_version, x->cr_uid == getuid() ? "own" : "other", x->cr_ngroups > 0 ? "> 0" : "0", x->cr_groups[0] == getgid() ? "own" : "other", sizeof *x); }
}
static void creds(const char *what, int fd) {
	uid_t u = 9999; gid_t g = 9999; printf("== credentials: %s\n", what); errno = 0; int r = getpeereid(fd, &u, &g);
	printf("  getpeereid %s uid %s gid %s\n", E(r), u == getuid() ? "own" : u == 9999 ? "untouched" : "other", g == getgid() ? "own" : g == 9999 ? "untouched" : "other");
	opt(fd, "LOCAL_PEERCRED", LOCAL_PEERCRED, sizeof(struct xucred)); opt(fd, "LOCAL_PEERCRED", LOCAL_PEERCRED, 8); opt(fd, "LOCAL_PEERPID", LOCAL_PEERPID, 4); opt(fd, "LOCAL_PEERPID", LOCAL_PEERPID, 2); opt(fd, "LOCAL_PEERPID", LOCAL_PEERPID, 16); opt(fd, "LOCAL_PEEREPID", LOCAL_PEEREPID, 4); opt(fd, "LOCAL_PEERUUID", LOCAL_PEERUUID, 16); opt(fd, "LOCAL_PEERTOKEN", LOCAL_PEERTOKEN, 32);
}
static void allcreds(void) {
	int s[2]; struct sockaddr_un a = {.sun_family = AF_UNIX}; snprintf(a.sun_path, sizeof a.sun_path, "/tmp/facts-%d", getpid());
	socketpair(AF_UNIX, SOCK_STREAM, 0, s); creds("stream pair", s[0]); close(s[1]); creds("stream pair, peer closed", s[0]); close(s[0]);
	socketpair(AF_UNIX, SOCK_DGRAM, 0, s); creds("datagram pair", s[0]); close(s[0]); close(s[1]);
	creds("unconnected stream", s[0] = socket(AF_UNIX, SOCK_STREAM, 0)); close(s[0]); tcp(s, AF_INET); creds("tcp", s[0]); close(s[0]); close(s[1]);
	int ls = socket(AF_UNIX, SOCK_STREAM, 0); bind(ls, (void *) &a, sizeof a); listen(ls, 1); creds("listening", ls); fflush(stdout);
	pid_t c = fork(); if (!c) { int f = socket(AF_UNIX, SOCK_STREAM, 0); connect(f, (void *) &a, sizeof a); creds("client, forked child of the server", f); fflush(stdout); sleep(1); _exit(0); }
	int f = accept(ls, NULL, NULL); usleep(300000); pid_t p = 0; socklen_t l = 4; getsockopt(f, SOL_LOCAL, LOCAL_PEERPID, &p, &l); printf("== server sees the client's pid: %s\n", p == c ? "yes" : p == getpid() ? "its own" : "no"); waitpid(c, NULL, 0); unlink(a.sun_path);
}

static volatile int got; static void h(int s) { got = s; }
static void info(void) {
	printf("== SIGINFO\n"); pid_t c = fork(); int st; if (!c) { sleep(1); _exit(3); }
	usleep(200000); kill(c, SIGINFO); waitpid(c, &st, 0); printf("  default: %s %d\n", WIFSIGNALED(st) ? "killed by" : "exits", WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
	signal(SIGINFO, h); raise(SIGINFO); printf("  handler gets %d\n", got); sigset_t m, o, pe; sigemptyset(&m); sigaddset(&m, SIGINFO); sigprocmask(SIG_BLOCK, &m, &o); got = 0; kill(getpid(), SIGINFO); sigpending(&pe); printf("  blocked: handler %d pending %d\n", got, sigismember(&pe, SIGINFO)); sigprocmask(SIG_BLOCK, NULL, &pe); printf("  in the mask %d\n", sigismember(&pe, SIGINFO)); sigprocmask(SIG_SETMASK, &o, NULL); printf("  unblocked: handler %d\n", got);
	signal(SIGINFO, SIG_IGN); got = 0; raise(SIGINFO); printf("  ignored: handler %d\n", got);
	kq = kqueue(); struct kevent k; struct timespec t = {0, 300000000}; EV_SET(&k, SIGINFO, EVFILT_SIGNAL, EV_ADD, 0, 0, 0); kevent(kq, &k, 1, NULL, 0, NULL); raise(SIGINFO); int n = kevent(kq, NULL, 0, &k, 1, &t); printf("  EVFILT_SIGNAL %d ident %d\n", n, n > 0 ? (int) k.ident : -1);
}

int main(void) {
	setvbuf(stdout, NULL, _IOLBF, 0); signal(SIGPIPE, SIG_IGN);
	streams(AF_INET, 0); streams(AF_INET, EV_CLEAR); streams(AF_UNIX, 0); streams(AF_UNIX, EV_CLEAR); pipes(0); pipes(EV_CLEAR);
	udp(AF_INET); udp(AF_INET6); udp(AF_UNIX); allcreds(); info(); return 0;
}
