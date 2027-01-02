/* SPDX-License-Identifier: GPL-3.0-only */
/* x86_64 guest threads by raw system calls, no library: what Darling's libpthread asks of the kernel. The first letter of
 * argv[1] picks the row; the exit status names the failed check. Run by tests/mldr/macos/guest_mt_run.sh. */
typedef unsigned long u64;
typedef unsigned int u32;

#define BSD(n) (0x2000000ul | (n))
#define SYS_exit BSD(1)
#define SYS_read BSD(3)
#define SYS_write BSD(4)
#define SYS_open BSD(5)
#define SYS_close BSD(6)
#define SYS_pipe BSD(42)
#define SYS_sigaltstack BSD(53)
#define SYS_gethostuuid BSD(142)
#define SYS_pthread_kill BSD(328)
#define SYS_mmap BSD(197)
#define SYS_disable_threadsignal BSD(331)
#define SYS_bsdthread_create BSD(360)
#define SYS_bsdthread_terminate BSD(361)
#define SYS_kqueue BSD(362)
#define SYS_kevent BSD(363)
#define SYS_bsdthread_register BSD(366)
#define SYS_workq_open BSD(367)
#define SYS_workq_kernreturn BSD(368)
#define SYS_kevent64 BSD(369)
#define SYS_thread_selfid BSD(372)
#define SYS_kevent_qos BSD(374)
#define SYS_fstatat64 BSD(470)
#define SYS_bsdthread_ctl BSD(478)
#define TRAP_mach_abs_time 0x1000003ul
#define TRAP_port_allocate 0x1000010ul
#define TRAP_thread_self 0x100001bul
#define TRAP_task_self 0x100001cul
#define TRAP_swtch_pri 0x100003bul
#define MACHDEP_set_tsd 0x3000003ul

static u64 sys6(u64 nr, u64 a, u64 b, u64 c, u64 d, u64 e, u64 f, int *err) {
	register u64 r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
	unsigned char cf;
	__asm__ volatile("syscall; setc %1" : "+a"(nr), "=q"(cf), "+d"(c) : "D"(a), "S"(b), "r"(r10), "r"(r8), "r"(r9)
	                 : "rcx", "r11", "memory", "cc");
	if (err) *err = cf;
	return nr;
}
#define SYS(nr, a, b, c) sys6(nr, (u64)(a), (u64)(b), (u64)(c), 0, 0, 0, 0)

static void quit(int status) { SYS(SYS_exit, status, 0, 0); __builtin_trap(); }
#define CHECK(x, n) do { if (!(x)) quit(n); } while (0)
static void yield(void) { SYS(TRAP_swtch_pri, 0, 0, 0); }
static u32 load(volatile u32 *p) { return __atomic_load_n(p, __ATOMIC_SEQ_CST); }
static void store(volatile u32 *p, u32 v) { __atomic_store_n(p, v, __ATOMIC_SEQ_CST); }
static void wait_for(volatile u32 *p, u32 v) { while (load(p) < v) yield(); }
static void add(volatile u32 *p) { __atomic_add_fetch(p, 1, __ATOMIC_SEQ_CST); }

static u64 gs_load(u64 off) { u64 v; __asm__ volatile("movq %%gs:(%1), %0" : "=r"(v) : "r"(off)); return v; }
static void gs_store(u64 off, u64 v) { __asm__ volatile("movq %1, %%gs:(%0)" : : "r"(off), "r"(v) : "memory"); }

/* the guest's thread: one mapping with the stack below and the "pthread" struct in the top page */
#define STACK 0x10000ul
#define BLOCK (STACK + 0x1000ul)
#define TSD_OFFSET 64
#define SELF_OFFSET 24
struct thread {
	u64 block, port, selfid, func, arg, flags, sp;
	volatile u32 done;
};

struct registration {
	u64 version, dispatch_queue_offset, main_qos;
	u32 tsd_offset, return_to_kernel_offset, mach_thread_self_offset;
	u64 stack_addr_hint;
	u32 mutex_default_policy, joinable_offset_bits;
};

extern void thread_start(void);
extern void wqthread_start(void);
__asm__(".text\n.globl _thread_start\n_thread_start:\n"
        "  movq %rsp, %rax\n  andq $-16, %rsp\n  pushq %rax\n  pushq %rax\n  callq _cstart\n  ud2\n"
        ".globl _wqthread_start\n_wqthread_start:\n"
        "  andq $-16, %rsp\n  callq _cwqstart\n  ud2\n"
        ".globl _start\n_start:\n  andq $-16, %rsp\n  callq _cmain\n  ud2\n");

static void register_threads(void) {
	struct registration r = {sizeof r, 0, 0, TSD_OFFSET, 0, SELF_OFFSET, 0, 0, 0};
	int err;
	u64 f = sys6(SYS_bsdthread_register, (u64)&thread_start, 0, 0x1000, (u64)&r, sizeof r, 0, &err);
	CHECK(!err, 2);
	CHECK((f & 0x4000001eul) == 0x4000001eul, 3); /* Darling's libpthread needs these */
}

void cstart(struct thread *t, u64 port, void (*func)(struct thread *), u64 arg, u64 sp, u64 flags) {
	while (!(flags & 0x01000000u)) yield(); /* wrongly accepted: let the creator report it */
	CHECK((u64)t == t->block + STACK, 60);
	CHECK(sp == (u64)t && (u64)func == t->func && arg == t->arg, 61);
	CHECK((flags & 0x10000000u) && (flags & ~0x10000000ul) == t->flags, 62);
	t->port = port;
	t->selfid = SYS(SYS_thread_selfid, 0, 0, 0);
	func(t);
	SYS(SYS_disable_threadsignal, 1, 0, 0);
	store(&t->done, 1);
	SYS(SYS_bsdthread_terminate, t->block, STACK, port); /* the struct page stays: others read it */
	CHECK(0, 63);
}

static struct thread *spawn_err(void (*func)(struct thread *), u64 arg, int *err) {
	u64 block = sys6(SYS_mmap, 0, BLOCK, 3, 0x1002, (u64)-1, 0, err);
	CHECK(!*err, 4);
	struct thread *t = (struct thread *)(block + STACK);
	t->block = block;
	t->func = (u64)func;
	t->arg = arg;
	t->flags = 0x01000000; /* PTHREAD_START_CUSTOM */
	u64 r = sys6(SYS_bsdthread_create, (u64)func, arg, (u64)t, (u64)t, t->flags, 0, err);
	CHECK(*err || r == (u64)t, 5);
	return *err ? (struct thread *)r : t;
}

static struct thread *spawn(void (*func)(struct thread *), u64 arg) {
	int err;
	struct thread *t = spawn_err(func, arg, &err);
	CHECK(!err, 6);
	return t;
}

static int fds[2];
static void make_pipe(void) {
	u64 w;
	unsigned char cf;
	u64 r = SYS_pipe;
	__asm__ volatile("syscall; setc %1" : "+a"(r), "=q"(cf), "=d"(w) : : "rcx", "r11", "memory", "cc");
	CHECK(!cf, 7);
	fds[0] = (int)r;
	fds[1] = (int)w;
}
static void put_byte(char c) { CHECK(SYS(SYS_write, fds[1], &c, 1) == 1, 8); }
static char get_byte(void) { char c = 0; CHECK(SYS(SYS_read, fds[0], &c, 1) == 1, 9); return c; }

static volatile u32 about, ready;
static volatile u32 got;

/* pipe_block: a thread blocked in read does not stop the others */
static void reader(struct thread *t) {
	store(&about, 1);
	store(&got, (unsigned char)get_byte());
}
static void row_pipe_block(void) {
	make_pipe();
	struct thread *t = spawn(reader, 0);
	wait_for(&about, 1);
	for (int i = 0; i < 100; i++) yield();
	put_byte('x');
	wait_for(&t->done, 1);
	CHECK(load(&got) == 'x', 10);
}

/* tsd: each thread has its own gs base, port and id */
#define N 4
static struct thread *all[N];
static volatile u64 self_trap[N];
static void tsd_thread(struct thread *t) {
	u64 i = t->arg;
	CHECK(gs_load(SELF_OFFSET) == t->port, 20); /* the kernel wrote the port before the thread ran */
	self_trap[i] = SYS(TRAP_thread_self, 0, 0, 0);
	gs_store(8, 1000 + i);
	add(&ready);
	wait_for(&ready, N);
	CHECK(gs_load(8) == 1000 + i, 21);
	CHECK(*(u64 *)((u64)t + TSD_OFFSET + 8) == 1000 + i, 22);
}
static void row_tsd(void) {
	static u64 own[16];
	SYS(MACHDEP_set_tsd, own, 0, 0);
	gs_store(8, 7);
	CHECK(own[1] == 7, 23);
	for (u64 i = 0; i < N; i++) all[i] = spawn(tsd_thread, i);
	for (int i = 0; i < N; i++) wait_for(&all[i]->done, 1);
	CHECK(gs_load(8) == 7, 24);
	const u64 me = SYS(SYS_thread_selfid, 0, 0, 0);
	for (int i = 0; i < N; i++) {
		CHECK(all[i]->port && all[i]->port == self_trap[i], 25);
		CHECK(all[i]->selfid && all[i]->selfid != me, 26);
		for (int j = 0; j < i; j++) CHECK(all[i]->port != all[j]->port && all[i]->selfid != all[j]->selfid, 27);
	}
}

/* main_ends: the process goes on when the main thread has ended */
static void last_thread(struct thread *t) {
	CHECK(get_byte() == 'm', 30);
	for (int i = 0; i < 2000; i++) yield();
	quit(5);
}
static void row_main_ends(void) {
	static char stack[0x3000];
	make_pipe();
	spawn(last_thread, 0);
	put_byte('m');
	SYS(SYS_bsdthread_terminate, ((u64)stack + 0x1000) & ~0xffful, 0x2000, 0);
	CHECK(0, 31);
}

/* exit_worker: exit() of any thread ends the process, also with the main thread blocked */
static void quitter(struct thread *t) {
	wait_for(&about, 1);
	for (int i = 0; i < 100; i++) yield();
	quit(3);
}
static void row_exit_worker(void) {
	make_pipe();
	spawn(quitter, 0);
	store(&about, 1);
	get_byte();
	CHECK(0, 32);
}

/* burst: 64 live threads at most, and ended ones give everything back */
static void waiter(struct thread *t) {
	add(&ready);
	get_byte();
}
static void nothing(struct thread *t) { add(&got); }
static void row_burst(void) {
	static struct thread *w[63];
	int err;
	make_pipe();
	for (int i = 0; i < 63; i++) w[i] = spawn(waiter, 0);
	wait_for(&ready, 63);
	u64 r = (u64)spawn_err(nothing, 0, &err);
	CHECK(err && r == 12, 40); /* ENOMEM */
	for (int i = 0; i < 63; i++) put_byte('g');
	for (int i = 0; i < 63; i++) wait_for(&w[i]->done, 1);
	for (int i = 0; i < 300; i++) {
		struct thread *t = spawn(nothing, 0);
		wait_for(&t->done, 1);
	}
	CHECK(load(&got) == 300, 41);
}

/* checks: what the kernel refuses */
static void row_checks(void) {
	int err;
	u64 b = sys6(SYS_mmap, 0, BLOCK, 3, 0x1002, (u64)-1, 0, &err);
	u64 r = sys6(SYS_bsdthread_create, (u64)nothing, 0, b + STACK, b + STACK, 0x01000000, 0, &err);
	CHECK(err && r == 22, 50); /* before register */
	register_threads();
	struct registration again = {sizeof again, 0, 0, TSD_OFFSET, 0, SELF_OFFSET, 0, 0, 0};
	r = sys6(SYS_bsdthread_register, (u64)&thread_start, 0, 0x1000, (u64)&again, sizeof again, 0, &err);
	CHECK(err && r == 22, 51);
	r = sys6(SYS_bsdthread_create, (u64)nothing, 0, b + STACK, b + STACK, 0, 0, &err);
	CHECK(err && r == 22, 52); /* without PTHREAD_START_CUSTOM */
	r = sys6(SYS_bsdthread_create, (u64)nothing, 0, b + STACK, 0x10, 0x01000000, 0, &err);
	CHECK(err && r == 14, 53); /* the port slot is not writable */
	SYS(SYS_bsdthread_ctl, 0x100, 0, 0);
	r = sys6(SYS_bsdthread_ctl, 0x1000, 1, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0, 55);
	r = sys6(SYS_bsdthread_ctl, 0x1000, 1, 1, 0, 0, 0, &err);
	CHECK(err && r == 22, 56);
	/* and the slot of that failed create is free again */
	for (int i = 0; i < 70; i++) {
		sys6(SYS_bsdthread_create, (u64)nothing, 0, b + STACK, 0x10, 0x01000000, 0, &err);
		CHECK(err, 54);
	}
	struct thread *t = spawn(nothing, 0);
	wait_for(&t->done, 1);
}

static volatile u32 wq_done;
void cwqstart(u64 pthread, u64 port, u64 stack_lo, u64 item, u64 wqflags, u64 nkevents) {
	int err;
	(void)item;
	if (nkevents == 0) {
		CHECK(port && gs_load(SELF_OFFSET) == port, 80);
		CHECK(wqflags == (0x00040000u | 0x00200000u | 0x00004000u | 3u), 81);
		CHECK(stack_lo < pthread && ((stack_lo - 0x1000ul) & 0xffful) == 0, 82);
		u64 r = sys6(SYS_workq_kernreturn, 0x004u, 1, 1, 0, 0, 0, &err);
		CHECK(err && r == 22, 83);
		sys6(SYS_workq_kernreturn, 0x004u, 0, 0, 0, 0, 0, &err);
		CHECK(0, 79);
	}
	CHECK(nkevents == (u64)-1, 85);
	CHECK(wqflags == (0x00020000u | 0x00200000u | 0x00004000u | 4u), 84);
	store(&wq_done, 1);
	SYS(SYS_bsdthread_terminate, stack_lo - 0x1000ul, 0x1000ul + 0x80000ul + 0x1000ul, port);
	CHECK(0, 86);
}

/* workq: workq_open, workq_kernreturn validation, QoS spawn, and THREAD_RETURN re-entry */
static void row_workq(void) {
	int err;
	u64 r = sys6(SYS_workq_open, 0, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 70);
	r = sys6(SYS_workq_kernreturn, 0x010u, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 71);
	struct registration reg = {sizeof reg, 0, 0, TSD_OFFSET, 0, SELF_OFFSET, 0, 0, 0};
	r = sys6(SYS_bsdthread_register, (u64)&thread_start, (u64)&wqthread_start, 0x1000, (u64)&reg, sizeof reg, 0, &err);
	CHECK(!err, 72);
	r = sys6(SYS_workq_kernreturn, 0x010u, 0, 0, 0, 0, 0, &err);
	CHECK(!err, 73);
	r = sys6(SYS_workq_kernreturn, 0x080u, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 73);
	r = sys6(SYS_workq_kernreturn, 0x200u, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 73);
	r = sys6(SYS_workq_kernreturn, 0x020u, 0, 1, 0x400, 0, 0, &err);
	CHECK(err && r == 22, 73);
	u32 cfg[2] = {0, 0};
	r = sys6(SYS_workq_kernreturn, 0x400u, (u64)cfg, sizeof cfg, 0, 0, 0, &err);
	CHECK(err && r == 45, 74);
	cfg[0] = 1;
	cfg[1] = 1;
	r = sys6(SYS_workq_kernreturn, 0x400u, (u64)cfg, sizeof cfg, 0, 0, 0, &err);
	CHECK(err && r == 45, 75);
	cfg[1] = 0;
	r = sys6(SYS_workq_kernreturn, 0x400u, (u64)cfg, sizeof cfg, 0, 0, 0, &err);
	CHECK(!err, 76);
	r = sys6(SYS_workq_open, 0, 0, 0, 0, 0, 0, &err);
	CHECK(!err, 77);
	r = sys6(SYS_workq_kernreturn, 0x080u, 0, 0, 0, 0, 0, &err);
	CHECK(!err, 77);
	r = sys6(SYS_workq_kernreturn, 0x200u, 0, 0, 0, 0, 0, &err);
	CHECK(!err, 77);
	r = sys6(SYS_workq_kernreturn, 0x020u, 0, 1, 0x400, 0, 0, &err);
	CHECK(!err, 78);
	wait_for(&wq_done, 1);
	static char stack[0x3000];
	SYS(SYS_bsdthread_terminate, ((u64)stack + 0x1000) & ~0xffful, 0x2000, 0);
	CHECK(0, 87);
}

struct g_kevent {
	u64 ident;
	short filter;
	unsigned short flags;
	u32 fflags;
	long data;
	u64 udata;
};
_Static_assert(sizeof(struct g_kevent) == 32, "kevent size");

/* kevent: EVFILT_MEMORYSTATUS (-14) receipt and EVFILT_TIMER NOTE_MACHTIME relative/absolute translation */
static void row_kevent(void) {
	int err;
	u64 kq = sys6(SYS_kqueue, 0, 0, 0, 0, 0, 0, &err);
	CHECK(!err && (long)kq >= 0, 90);
	struct g_kevent ch = {0}, ev = {0};
	struct { u64 sec, nsec; } ts = {0, 0};
	ch.filter = -14; /* EVFILT_MEMORYSTATUS */
	ch.flags = 0x0041; /* EV_ADD | EV_RECEIPT */
	ch.fflags = 0x7;
	u64 r = sys6(SYS_kevent, kq, (u64)&ch, 1, (u64)&ev, 1, (u64)&ts, &err);
	/* EV_ERROR receipt flag */
	CHECK(!err && r == 1 && (ev.flags & 0x4000) && ev.data == 0, 91); /* arch-lint: not-page */
	ts.sec = 0;
	ts.nsec = 500000000ul;
	ch = (struct g_kevent){.ident = 1, .filter = -7, .flags = 0x0011, .fflags = 0x0100, .data = 50000000};
	ev = (struct g_kevent){0};
	r = sys6(SYS_kevent, kq, (u64)&ch, 1, (u64)&ev, 1, (u64)&ts, &err);
	CHECK(!err && r == 1 && ev.ident == 1 && ev.filter == -7, 92);
	const u64 now = SYS(TRAP_mach_abs_time, 0, 0, 0);
	struct { u64 sec, nsec; } ts0 = {0, 0};
	ch = (struct g_kevent){.ident = 3, .filter = -7, .flags = 0x0011, .fflags = 0x0108, .data = (long)(now + 2000000000ul)};
	ev = (struct g_kevent){0};
	r = sys6(SYS_kevent, kq, (u64)&ch, 1, (u64)&ev, 1, (u64)&ts0, &err);
	CHECK(!err && r == 0, 94);
	ch = (struct g_kevent){.ident = 2, .filter = -7, .flags = 0x0011, .fflags = 0x0108, .data = (long)(now + 20000000ul)};
	ev = (struct g_kevent){0};
	r = sys6(SYS_kevent, kq, (u64)&ch, 1, (u64)&ev, 1, (u64)&ts, &err);
	CHECK(!err && r == 1 && ev.ident == 2 && ev.filter == -7, 93);
}

/* app: synthetic gethostuuid (142), per-thread sigaltstack (53), and EVFILT_MACHPORT fflags=0x700020e receipt */
static void row_app(const char *lnk) {
	int err;
	unsigned char uuid[16] = {0};
	static const unsigned char want_uuid[16] = {
		0x44, 0x61, 0x72, 0x6c, 0x69, 0x6e, 0x47, 0x00,
		0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
	};
	u64 r = sys6(SYS_gethostuuid, 0, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 14, 100);
	struct { long sec, nsec; } bad_ts = {0, 1000000000};
	r = sys6(SYS_gethostuuid, (u64)uuid, (u64)&bad_ts, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 101);
	struct { long sec, nsec; } neg_ts = {-1, 0};
	r = sys6(SYS_gethostuuid, (u64)uuid, (u64)&neg_ts, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 115);
	r = sys6(SYS_gethostuuid, (u64)uuid, 0x10, 0, 0, 0, 0, &err);
	CHECK(err && r == 14, 116);
	struct { long sec, nsec; } ok_ts = {0, 500};
	r = sys6(SYS_gethostuuid, (u64)uuid, (u64)&ok_ts, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0, 102);
	for (int i = 0; i < 16; i++) CHECK(uuid[i] == want_uuid[i], 103);
	r = sys6(SYS_gethostuuid, (u64)uuid, 0, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0, 117);

	struct { u64 sp, size; int flags, pad; } ss = {0}, oss = {0};
	static char alt_buf[32768];
	r = sys6(SYS_sigaltstack, 0, (u64)&oss, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0 && oss.flags == 4, 104);
	ss.sp = (u64)alt_buf; ss.size = 1024; ss.flags = 0;
	r = sys6(SYS_sigaltstack, (u64)&ss, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 12, 105);
	ss.size = sizeof alt_buf; ss.flags = 2;
	r = sys6(SYS_sigaltstack, (u64)&ss, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 106);
	ss.flags = 0; oss = (typeof(oss)){0};
	r = sys6(SYS_sigaltstack, (u64)&ss, (u64)&oss, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0 && oss.flags == 4, 107);
	oss = (typeof(oss)){0};
	r = sys6(SYS_sigaltstack, 0, (u64)&oss, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0 && oss.sp == (u64)alt_buf && oss.size == sizeof alt_buf && oss.flags == 0, 108);
	ss = (typeof(ss)){.sp = 0, .size = 0, .flags = 4};
	r = sys6(SYS_sigaltstack, (u64)&ss, (u64)&ss, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0 && ss.sp == (u64)alt_buf && ss.flags == 0, 109);
	oss = (typeof(oss)){0};
	r = sys6(SYS_sigaltstack, 0, (u64)&oss, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0 && oss.sp == 0 && oss.size == 0 && oss.flags == 4, 118);

	u64 task = SYS(TRAP_task_self, 0, 0, 0);
	u32 pset = 0;
	r = SYS(TRAP_port_allocate, task, 3 /* MACH_PORT_RIGHT_PORT_SET */, &pset);
	CHECK(r == 0 && pset != 0, 110);
	u64 kq = sys6(SYS_kqueue, 0, 0, 0, 0, 0, 0, &err);
	CHECK(!err && (long)kq >= 0, 111);
	struct { u64 sec, nsec; } ts0 = {0, 0};
	struct g_kevent bad_ch = {.ident = 0xdeadbeefu, .filter = -8, .flags = 0x0041, .fflags = 0x700020eu};
	struct g_kevent ev = {0};
	r = sys6(SYS_kevent, kq, (u64)&bad_ch, 1, (u64)&ev, 1, (u64)&ts0, &err);
	CHECK(err && r == 22, 119);
	struct g_kevent ch = {.ident = pset, .filter = -8, .flags = 0x0041, .fflags = 0x700020eu};
	ev = (struct g_kevent){0};
	r = sys6(SYS_kevent, kq, (u64)&ch, 1, (u64)&ev, 1, (u64)&ts0, &err);
	/* EV_ERROR receipt flag */
	CHECK(!err, 112);
	CHECK(r == 1, 113);
	CHECK(ev.flags & 0x4000, 114); /* arch-lint: not-page */
	CHECK(ev.data == 0, 150 + (ev.data < 100 ? (int)ev.data : 99));

	u64 self_port = SYS(TRAP_thread_self, 0, 0, 0);
	r = sys6(SYS_pthread_kill, self_port, 32, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 120);
	r = sys6(SYS_pthread_kill, self_port, (u64)-1, 0, 0, 0, 0, &err);
	CHECK(err && r == 22, 123);
	r = sys6(SYS_pthread_kill, 0xdeadbeefu, 0, 0, 0, 0, 0, &err);
	CHECK(err && r == 3, 121);
	r = sys6(SYS_pthread_kill, self_port, 0, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0, 122);
	r = sys6(SYS_pthread_kill, self_port | (1ull << 32), 0, 0, 0, 0, 0, &err);
	CHECK(!err && r == 0, 124);

	unsigned char st[144];
#define ST_CLR() do { for (int i = 0; i < 144; i++) st[i] = 0; } while (0)
#define ST_MODE() (*(unsigned short *)(st + 4))
#define ST_NLINK() (*(unsigned short *)(st + 6))
#define ST_INO() (*(u64 *)(st + 8))
#define ST_RDEV() (*(unsigned int *)(st + 24))
#define ST_SZ() (*(u64 *)(st + 96))
	ST_CLR();
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, 0, 0, 0, &err);
	CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0020000 && ST_NLINK() >= 1 && ST_INO() != 0 && ST_RDEV() != 0, 125);
	ST_CLR();
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, 0x20, 0, 0, &err);
	CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0020000 && ST_RDEV() != 0, 129);
	ST_CLR();
	r = sys6(SYS_fstatat64, 99, (u64)"/dev/null", (u64)st, 0, 0, 0, &err);
	CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0020000, 132);
	if (lnk && lnk[0]) {
		ST_CLR();
		r = sys6(SYS_fstatat64, (u64)-2, (u64)lnk, (u64)st, 0, 0, 0, &err);
		CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0020000, 133);
		ST_CLR();
		r = sys6(SYS_fstatat64, (u64)-2, (u64)lnk, (u64)st, 0x20, 0, 0, &err);
		CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0120000 && ST_SZ() == 9, 134);
	}
	u64 dfd = sys6(SYS_open, (u64)".", 0, 0, 0, 0, 0, &err);
	CHECK(!err && (long)dfd >= 0, 130);
	ST_CLR();
	r = sys6(SYS_fstatat64, dfd, (u64)".", (u64)st, 0, 0, 0, &err);
	CHECK(!err && r == 0 && (ST_MODE() & 0170000) == 0040000, 131);
	(void)sys6(SYS_close, dfd, 0, 0, 0, 0, 0, &err);
	r = sys6(SYS_fstatat64, 0, (u64)".", (u64)st, 0, 0, 0, &err);
	CHECK(err && r == 9, 135);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"", (u64)st, 0, 0, 0, &err);
	CHECK(err && r == 2, 136);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, 0x0200, 0, 0, &err);
	CHECK(err && r == 22, 126);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, 0x0400, 0, 0, &err);
	CHECK(err && r == 22, 137);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, 0x0800, 0, 0, &err);
	CHECK(err && r == 22, 138);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)st, (u64)-1, 0, 0, &err);
	CHECK(err && r == 22, 139);
	r = sys6(SYS_fstatat64, 99, (u64)"null", (u64)st, 0, 0, 0, &err);
	CHECK(err && r == 9, 127);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", 0x10, 0, 0, 0, &err);
	CHECK(err && r == 14, 128);
	r = sys6(SYS_fstatat64, (u64)-2, (u64)"/dev/null", (u64)-64, 0, 0, 0, &err);
	CHECK(err && r == 14, 140);
}

void cmain(u64 argc, char **argv) {
	const char row = argc > 1 ? argv[1][0] : 0;
	if (row == 'c') { row_checks(); quit(0); }
	if (row == 'w') { row_workq(); quit(0); }
	if (row == 'k') { row_kevent(); quit(0); }
	if (row == 'a') { row_app(argc > 2 ? argv[2] : 0); quit(0); }
	register_threads();
	switch (row) {
	case 'p': row_pipe_block(); break;
	case 't': row_tsd(); break;
	case 'm': row_main_ends(); break;
	case 'e': row_exit_worker(); break;
	case 'b': row_burst(); break;
	default: quit(1);
	}
	quit(0);
}
