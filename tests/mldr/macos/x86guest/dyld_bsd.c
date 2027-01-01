// SPDX-License-Identifier: GPL-3.0-only
// Raw BSD calls of a guest that dyld_stub.c started: the ones guest_bsd.h answers. Prints "name error value" per call.
// argv[1] picks a call that must end the guest.
typedef unsigned long long u64;

static long call(long nr, u64 a, u64 b, u64 c, u64 d, u64 e, u64 f, int *err)
{
	long r;
	unsigned char carry;
	register u64 r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
	__asm__ volatile("syscall\n\tsetc %1" : "=a"(r), "=q"(carry), "+d"(c)
			 : "a"(0x2000000 | nr), "D"(a), "S"(b), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory", "cc");
	*err = carry ? (int)r : 0;
	return carry ? -1 : r;
}
static u64 len(const char *s) { u64 n = 0; while (s[n]) n++; return n; }
static void say(const char *s) { int e; call(397, 1, (u64)s, len(s), 0, 0, 0, &e); } /* write$NOCANCEL */
static void num(long v)
{
	char b[24]; int n = sizeof b, neg = v < 0;
	u64 u = neg ? -(u64)v : (u64)v;
	b[--n] = 0;
	do { b[--n] = (char)('0' + u % 10); u /= 10; } while (u);
	if (neg) b[--n] = '-';
	say(b + n);
}
static void row(const char *name, int err, long v) { say(name); say(" "); num(err); say(" "); num(v); say("\n"); }
static void text(const char *name, int err, const char *v) { say(name); say(" "); num(err); say(" "); say(v); say("\n"); }

static int byname(const char *name, void *old, u64 *oldlen, const void *new, u64 newlen)
{
	int e;
	call(274, (u64)name, len(name), (u64)old, (u64)oldlen, (u64)new, newlen, &e);
	return e;
}

int main(int argc, char **argv, char **envp, char **apple)
{
	(void)envp;
	int e;
	char s[1200];
	u64 n, v;
	if (argc > 1) {
		n = sizeof s;
		if (argv[1][0] == 'n')
			byname("hw.nosuch", s, &n, 0, 0);
		if (argv[1][0] == 'm') {
			int mib[2] = { 6, 99 };
			call(202, (u64)mib, 2, (u64)s, (u64)&n, 0, 0, &e);
		}
		if (argv[1][0] == 'a')
			call(521, 6, 1, 0, 0, (u64)"boom", 0, &e);
		if (argv[1][0] == 'p')
			call(336, 2, call(20, 0, 0, 0, 0, 0, 0, &e), 3, 0, (u64)s, sizeof s, &e);
		return 9;
	}
	n = sizeof s; e = byname("kern.osrelease", s, &n, 0, 0); text("osrelease", e, s); row("osrelease_len", 0, (long)n);
	n = sizeof s; e = byname("kern.hostname", s, &n, 0, 0); text("hostname", e, s);
	n = sizeof s; e = byname("hw.machine", s, &n, 0, 0); text("machine", e, s);
	n = 8; v = ~0ull; e = byname("hw.pagesize", &v, &n, 0, 0); row("pagesize", e, (long)v);
	int mib[2] = { 6, 7 };
	n = 8; v = ~0ull; call(202, (u64)mib, 2, (u64)&v, (u64)&n, 0, 0, &e); row("mib_pagesize", e, (long)v);
	mib[0] = 1; mib[1] = 2;
	n = 0; call(202, (u64)mib, 2, 0, (u64)&n, 0, 0, &e); row("size_only", e, (long)n);
	s[3] = 'x'; n = 3; e = byname("kern.ostype", s, &n, 0, 0); row("short", e, (long)n); row("short_kept", 0, s[3] == 'x' && s[2] == 'r');
	n = 8; e = byname("kern.ostype", s, &n, "x", 2); row("set", e, 0);
	n = 8; e = byname("sysctl.proc_translated", &v, &n, 0, 0); row("translated", e, 0);
	n = 8; e = byname("hw.ncpu", &v, &n, 0, 0); row("ncpu", e, (int)v > 0 && n == 4);
	n = 8; v = 0; e = byname("kern.usrstack64", &v, &n, 0, 0); row("usrstack", e, v == 0x200100000ull);
	n = 8; e = byname("kern.ostype", (void *)16, &n, 0, 0); row("bad_old", e, 0);
	call(274, 16, 5, 0, (u64)&n, 0, 0, &e); row("bad_name", e, 0);
	e = byname("kern.ostype", s, (u64 *)"ro", 0, 0); row("bad_len", e, 0);

	const long pid = call(20, 0, 0, 0, 0, 0, 0, &e);
	call(336, 2, (u64)pid, 11, 0, (u64)s, sizeof s, &e); text("pidpath", e, s);
	row("pidpath_is_apple0", 0, apple[0][0] == 'e' && len(apple[0]) == 16 + len(s));
	call(336, 2, 1, 11, 0, (u64)s, sizeof s, &e); row("pidpath_other", e, 0);
	call(336, 2, (u64)pid, 11, 0, (u64)s, 4, &e); row("pidpath_small", e, 0);
	unsigned flags = 7;
	call(169, (u64)pid, 0, (u64)&flags, 4, 0, 0, &e); row("csops", e, flags);
	call(169, 1, 0, (u64)&flags, 4, 0, 0, &e); row("csops_other", e, 0);

	call(75, 0x200000000ull, 0x1000, 7, 0, 0, 0, &e); row("madvise", e, 0);
	call(75, 0x200000001ull, 0x1000, 7, 0, 0, 0, &e); row("madvise_unaligned", e, 0);
	struct { u64 handler, tramp; unsigned mask, flags; } act = { 0x1234, 0x5678, 5, 2 };
	struct { u64 handler; unsigned mask, flags; } old = { 9, 9, 9 };
	call(46, 15, (u64)&act, (u64)&old, 0, 0, 0, &e); row("sigaction_first", e, (long)old.handler);
	call(46, 15, 0, (u64)&old, 0, 0, 0, &e); row("sigaction_back", e, (long)(old.handler * 100 + old.mask * 10 + old.flags));
	call(46, 9, (u64)&act, 0, 0, 0, 0, &e); row("sigaction_kill", e, 0);
	unsigned set = 0x4100, was = 7;
	call(48, 1, (u64)&set, (u64)&was, 0, 0, 0, &e); row("mask_block", e, was);
	call(329, 3, 0, (u64)&was, 0, 0, 0, &e); row("mask_read", e, was);

	call(97, 1, 2, 0, 0, 0, 0, &e); row("socket", e, 0);
	call(98, 3, 0, 0, 0, 0, 0, &e); row("connect", e, 0);
	call(220, 16, 16, 16, 16, 0, 0, &e); row("getattrlist", e, 0);
	call(427, 16, 16, 16, 16, 0, 0, &e); row("fsgetpath", e, 0);
	call(294, 16, 0, 0, 0, 0, 0, &e); row("shared_region", e, 0);
	call(381, 16, 0, 0, 0, 0, 0, &e); row("mac_syscall", e, 0);
	call(234, 16, 16, 16, 0, 0, 0, &e); row("getxattr", e, 0);
	call(15, 16, 0, 0, 0, 0, 0, &e); row("chmod", e, 0);
	row("commpage_translated", 0, (*(volatile unsigned char *)0x7fffffe00017ull >> 6) & 1);
	return 0;
}
