/* SPDX-License-Identifier: GPL-3.0-only */
/* guest_mach_calls on a real gmem window, without an emulator: the test plays the guest, writing its memory and calling
 * the traps as an engine would, and then asks the host's Mach what really happened. */
#include "gmem.h"
#include "guest_mach_calls.h"
#include "guest_mach_priv.h"

#include <mach/mach.h>
#include <mach/mach_time.h>
#include <pthread.h>
#include <signal.h>
#include <sys/wait.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int g_fail;
#define CHECK(c) do { if (!(c)) { g_fail++; printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #c); fflush(stdout); } } while (0)

#define WIN_BASE 0x300000000ULL
#define WIN_SIZE 0x10000000ULL

static struct guest_sys gs;

static void die(const char *fmt, ...)
{
	va_list ap;
	va_start(ap, fmt);
	vprintf(fmt, ap);
	va_end(ap);
	printf("\n");
	fflush(stdout);
	_exit(70);
}

/* A fresh guest region of n bytes, readable and writable; its guest address. */
static uint64_t gmalloc(uint64_t n)
{
	uint64_t at = 0;
	if (guest_sys_vm_alloc(&gs, true, 0, n, 0, &at)) die("gmalloc failed");
	return at;
}
static void *host(uint64_t g) { return gs.win + g; }
static uint32_t rd32(uint64_t g) { uint32_t v; memcpy(&v, host(g), 4); return v; }

static uint64_t trap(struct gmc *g, unsigned nr, uint64_t a0, uint64_t a1, uint64_t a2, uint64_t a3, uint64_t a4,
    uint64_t a5, uint64_t a6, uint64_t a7, uint64_t a8)
{
	const uint64_t a[GMC_ARGS] = { a0, a1, a2, a3, a4, a5, a6, a7, a8 };
	return guest_mach_trap(g, nr, a);
}
#define T(...) T9(__VA_ARGS__, 0, 0, 0, 0, 0, 0, 0, 0, 0)
#define T9(g, nr, a, b, c, d, e, f, h, i, j, ...) trap(g, nr, a, b, c, d, e, f, h, i, j)

/* A port of the engine's own is one the guest was never given: no trap may reach it. */
static mach_port_t engine_port(void)
{
	mach_port_t p = MACH_PORT_NULL;
	CHECK(mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &p) == KERN_SUCCESS);
	return p;
}

/* 4 or 8 bytes of guest memory in the guest's byte order */
static void put(struct gmc *g, uint64_t at, uint64_t v, unsigned n) { gmc_store(g, host(at), v, n); }
static uint64_t get(struct gmc *g, uint64_t at, unsigned n) { return gmc_load(g, host(at), n); }

/* A port of the guest's with a send right of its own under the same name. */
static mach_port_name_t guest_port(struct gmc *g)
{
	const uint64_t out = gmalloc(4096);
	CHECK(T(g, 16, mach_task_self(), MACH_PORT_RIGHT_RECEIVE, out) == KERN_SUCCESS);
	const mach_port_name_t p = (mach_port_name_t)get(g, out, 4);
	CHECK(T(g, 21, mach_task_self(), p, p, MACH_MSG_TYPE_MAKE_SEND) == KERN_SUCCESS);
	return p;
}

static mach_port_urefs_t refs_of(mach_port_t p, mach_port_right_t right)
{
	mach_port_urefs_t n = 0;
	return mach_port_get_refs(mach_task_self(), p, right, &n) ? 0 : n;
}

static void port_rows(struct gmc *g)
{
	const mach_port_t task = mach_task_self(), mine = engine_port();
	const uint64_t out = gmalloc(4096), opts = out + 256;
	const mach_port_name_t p = guest_port(g);
	mach_port_type_t type = 0;
	CHECK(mach_port_type(task, p, &type) == KERN_SUCCESS && type == (MACH_PORT_TYPE_RECEIVE | MACH_PORT_TYPE_SEND));
	CHECK(T(g, 16, task, MACH_PORT_RIGHT_PORT_SET, out) == KERN_SUCCESS);
	const mach_port_name_t set = (mach_port_name_t)get(g, out, 4);
	CHECK(T(g, 22, task, p, set) == KERN_SUCCESS);
	CHECK(T(g, 23, task, p, set) == KERN_SUCCESS);
	CHECK(T(g, 76, task, p, out) == KERN_SUCCESS && get(g, out, 4) == type);
	CHECK(T(g, 19, task, p, MACH_PORT_RIGHT_SEND, (uint64_t)-1) == KERN_SUCCESS);
	CHECK(T(g, 18, task, p) == KERN_INVALID_RIGHT);
	/* construct with a send right and a queue limit; context is the 64-bit argument */
	memset(host(opts), 0, 24);
	put(g, opts, MPO_INSERT_SEND_RIGHT | MPO_QLIMIT, 4);
	put(g, opts + 4, 7, 4);
	const uint64_t context = 0x1122334455667788ull;
	CHECK((g->abi == GM_ABI_X86_64 ? T(g, 24, task, opts, context, out)
	    : g->abi == GM_ABI_PPC ? T(g, 24, task, opts, context >> 32, (uint32_t)context, out)
	    : T(g, 24, task, opts, (uint32_t)context, context >> 32, out)) == KERN_SUCCESS);
	const mach_port_name_t made = (mach_port_name_t)get(g, out, 4);
	mach_port_context_t got = 0;
	CHECK(mach_port_get_context(task, made, &got) == KERN_SUCCESS && got == context);
	struct mach_port_limits lim = { 0 };
	mach_msg_type_number_t n = MACH_PORT_LIMITS_INFO_COUNT;
	CHECK(mach_port_get_attributes(task, made, MACH_PORT_LIMITS_INFO, (mach_port_info_t)&lim, &n) == KERN_SUCCESS && lim.mpl_qlimit == 7);
	/* the engine's own port and another task do not exist for the guest */
	CHECK(T(g, 18, task, mine) == KERN_INVALID_NAME);
	CHECK(T(g, 19, task, mine, MACH_PORT_RIGHT_RECEIVE, (uint64_t)-1) == KERN_INVALID_NAME);
	CHECK(T(g, 21, task, mine, mine, MACH_MSG_TYPE_MAKE_SEND) == KERN_INVALID_NAME);
	CHECK(T(g, 21, task, mine, p, MACH_MSG_TYPE_MAKE_SEND) == KERN_NAME_EXISTS);
	CHECK(refs_of(mine, MACH_PORT_RIGHT_RECEIVE) == 1 && refs_of(mine, MACH_PORT_RIGHT_SEND) == 0);
	CHECK(T(g, 16, mine, MACH_PORT_RIGHT_RECEIVE, out) == KERN_INVALID_TASK);
	/* the task and host ports cannot be dropped */
	CHECK(T(g, 18, task, task) == KERN_SUCCESS && T(g, 18, task, T(g, 29)) == KERN_SUCCESS);
	CHECK(refs_of(task, MACH_PORT_RIGHT_SEND) > 0);
	/* mach_reply_port (26) yields a receive-only right; thread_get_special_reply_port (50) yields receive+send */
	const mach_port_name_t r26 = (mach_port_name_t)T(g, 26);
	CHECK(r26 != MACH_PORT_NULL && gmc_kind_of(g, r26) == GMC_PORT);
	type = 0;
	CHECK(mach_port_type(task, r26, &type) == KERN_SUCCESS && type == MACH_PORT_TYPE_RECEIVE);
	CHECK(T(g, 19, task, r26, MACH_PORT_RIGHT_RECEIVE, (uint64_t)-1) == KERN_SUCCESS);
	CHECK(gmc_kind_of(g, r26) == GMC_NONE);
	const mach_port_name_t r50 = (mach_port_name_t)T(g, 50);
	CHECK(r50 != MACH_PORT_NULL && gmc_kind_of(g, r50) == GMC_PORT);
	type = 0;
	CHECK(mach_port_type(task, r50, &type) == KERN_SUCCESS && type == (MACH_PORT_TYPE_RECEIVE | MACH_PORT_TYPE_SEND));
	CHECK((g->abi == GM_ABI_X86_64 ? T(g, 25, task, r50, (uint64_t)-1, 0) : T(g, 25, task, r50, (uint64_t)-1, 0, 0)) == KERN_SUCCESS);
	CHECK(gmc_kind_of(g, r50) == GMC_NONE && mach_port_type(task, r50, &type) == KERN_INVALID_NAME);
	/* guest_mach_owns_port: true only for guest GMC_PORT names */
	CHECK(guest_mach_owns_port(g, p));
	CHECK(!guest_mach_owns_port(g, mine));
	CHECK(!guest_mach_owns_port(g, task));
	CHECK(!guest_mach_owns_port(g, (mach_port_name_t)T(g, 29)));
	CHECK(!guest_mach_owns_port(g, (mach_port_name_t)T(g, 27)));
	CHECK(!guest_mach_owns_port(g, MACH_PORT_NULL));
	CHECK(!guest_mach_owns_port(g, MACH_PORT_DEAD));
	CHECK(!guest_mach_owns_port(NULL, p));
	mach_port_mod_refs(task, mine, MACH_PORT_RIGHT_RECEIVE, -1);
}

static void vm_rows(struct gmc *g)
{
	const mach_port_t task = mach_task_self();
	const bool x = g->abi == GM_ABI_X86_64, ppc = g->abi == GM_ABI_PPC;
	const uint64_t out = gmalloc(4096);
	uint64_t a[GMC_ARGS] = { 0 };
	unsigned n = 0;
#define ARG(v) a[n++] = (v)
#define ARG64(v) do { if (x) ARG(v); else { ARG(ppc ? 0 : (uint32_t)(v)); ARG(ppc ? (uint32_t)(v) : 0); } } while (0)
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG(out); ARG64(0x5000); ARG(VM_FLAGS_ANYWHERE);
	CHECK(guest_mach_trap(g, 10, a) == KERN_SUCCESS);
	const uint64_t at = get(g, out, 8);
	CHECK(at && gmem_check((uint64_t)host(at), 0x5000, GMEM_PROT_READ | GMEM_PROT_WRITE) == 0);
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG64(at + 0x1000); ARG64(1); ARG(0); ARG(VM_PROT_READ);
	CHECK(guest_mach_trap(g, 14, a) == KERN_SUCCESS);
	CHECK(gmem_query((uint64_t)host(at + 0x1000)) == GMEM_PROT_READ);
	CHECK(gmem_query((uint64_t)host(at + 0x2000)) == (GMEM_PROT_READ | GMEM_PROT_WRITE));
	/* fixed over a mapping: refused, and with overwrite replaced by zeros */
	*(uint32_t *)host(at) = 5;
	put(g, out, at, 8);
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG(out); ARG64(0x1000); ARG(VM_FLAGS_FIXED);
	CHECK(guest_mach_trap(g, 10, a) == KERN_NO_SPACE);
	CHECK(*(uint32_t *)host(at) == 5);
	a[n - 1] = VM_FLAGS_FIXED | VM_FLAGS_OVERWRITE;
	CHECK(guest_mach_trap(g, 10, a) == KERN_SUCCESS && *(uint32_t *)host(at) == 0);
	/* map with an alignment mask and read-only protection */
	put(g, out, 0, 8);
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG(out); ARG64(0x1000); ARG64(0xfffff); ARG(VM_FLAGS_ANYWHERE); ARG(VM_PROT_READ);
	CHECK(guest_mach_trap(g, 15, a) == KERN_SUCCESS);
	const uint64_t al = get(g, out, 8);
	CHECK(al && !(al & 0xfffff) && gmem_query((uint64_t)host(al)) == GMEM_PROT_READ);
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG64(at); ARG64(0x5000);
	CHECK(guest_mach_trap(g, 12, a) == KERN_SUCCESS);
	CHECK(gmem_query((uint64_t)host(at)) <= 0 && gmem_query((uint64_t)host(at + 0x4000)) <= 0);
	/* outside the window, and a task that is not the guest's */
	memset(a, 0, sizeof a); n = 0; ARG(task); ARG64(WIN_SIZE); ARG64(0x1000);
	CHECK(guest_mach_trap(g, 12, a) == KERN_INVALID_ADDRESS);
	memset(a, 0, sizeof a); n = 0; ARG(engine_port()); ARG(out); ARG64(0x1000); ARG(VM_FLAGS_ANYWHERE);
	CHECK(guest_mach_trap(g, 10, a) == KERN_INVALID_TASK);
}

/* the guest's mach_msg (trap 31) on one buffer */
static kern_return_t msg(struct gmc *g, uint64_t buf, uint32_t option, uint32_t ssize, uint32_t rsize, mach_port_name_t rcv, uint32_t timeout)
{
	return (kern_return_t)T(g, 31, buf, option, ssize, rsize, rcv, timeout, 0);
}

static void header(struct gmc *g, uint64_t at, uint32_t bits, uint32_t size, mach_port_name_t to, mach_port_name_t reply, uint32_t id)
{
	memset(host(at), 0, 256);
	put(g, at, bits, 4);
	put(g, at + 4, size, 4);
	put(g, at + 8, to, 4);
	put(g, at + 12, reply, 4);
	put(g, at + 20, id, 4);
}

#define SEND_BITS MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0)

/* A complex message of three descriptors to port p: a send right of q, out-of-line bytes, and an out-of-line array of one
 * port. Returns its size in the guest's layout. */
static uint32_t rich(struct gmc *g, uint64_t at, mach_port_name_t p, mach_port_name_t q, uint64_t ool, uint32_t len, uint64_t names)
{
	const bool wide = g->abi == GM_ABI_X86_64;
	const uint32_t dsize = wide ? 16 : 12, size = 24 + 4 + 12 + 2 * dsize + 4;
	header(g, at, SEND_BITS | MACH_MSGH_BITS_COMPLEX, size, p, 0, 77);
	put(g, at + 24, 3, 4);
	uint8_t *d = host(at + 28);
	put(g, at + 28, q, 4);
	d[10] = MACH_MSG_TYPE_MAKE_SEND;
	d += 12;
	put(g, at + 40, ool, wide ? 8 : 4);
	put(g, at + 40 + (wide ? 12 : 4), len, 4);
	d[9] = MACH_MSG_VIRTUAL_COPY;
	d[11] = MACH_MSG_OOL_DESCRIPTOR;
	d += dsize;
	put(g, at + 40 + dsize, names, wide ? 8 : 4);
	put(g, at + 40 + dsize + (wide ? 12 : 4), 1, 4);
	d[10] = MACH_MSG_TYPE_MAKE_SEND;
	d[11] = MACH_MSG_OOL_PORTS_DESCRIPTOR;
	put(g, at + size - 4, 0xcafe, 4);
	return size;
}

static void msg_rows(struct gmc *g)
{
	const bool wide = g->abi == GM_ABI_X86_64;
	const mach_port_t task = mach_task_self(), mine = engine_port();
	CHECK(mach_port_insert_right(task, mine, mine, MACH_MSG_TYPE_MAKE_SEND) == KERN_SUCCESS);
	const mach_port_name_t p = guest_port(g), q = guest_port(g);
	const uint64_t buf = gmalloc(4096), big = gmalloc(65536), names = gmalloc(4096);
	for (unsigned i = 0; i < 40000; i += 4) put(g, big + i, i, 4);
	put(g, names, q, 4);
	const uint32_t size = rich(g, buf, p, q, big, 40000, names);
	CHECK(msg(g, buf, MACH_SEND_MSG | MACH_RCV_MSG | MACH_RCV_TIMEOUT, size, 512, p, 1000) == MACH_MSG_SUCCESS);
	CHECK(get(g, buf + 20, 4) == 77 && get(g, buf + 12, 4) == p && get(g, buf + 24, 4) == 3);
	CHECK(get(g, buf + 28, 4) == q);
	const uint32_t dsize = wide ? 16 : 12;
	const uint64_t got = get(g, buf + 40, wide ? 8 : 4);
	CHECK(got && got != big && !memcmp(host(got), host(big), 40000));
	const uint64_t arr = get(g, buf + 40 + dsize, wide ? 8 : 4);
	CHECK(arr && arr != names && get(g, arr, 4) == q);
	CHECK(get(g, buf + size - 4, 4) == 0xcafe);
	/* a receive with nothing there */
	CHECK(msg(g, buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 512, p, 10) == MACH_RCV_TIMED_OUT);
	/* too large: the header comes back, the message stays for a larger receive */
	header(g, buf, SEND_BITS, 224, p, 0, 88);
	CHECK(msg(g, buf, MACH_SEND_MSG, 224, 0, 0, 0) == MACH_MSG_SUCCESS);
	CHECK(msg(g, buf, MACH_RCV_MSG | MACH_RCV_LARGE | MACH_RCV_TIMEOUT, 0, 64, p, 100) == MACH_RCV_TOO_LARGE);
	CHECK(get(g, buf + 4, 4) == 224);
	CHECK(msg(g, buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 512, p, 100) == MACH_MSG_SUCCESS && get(g, buf + 20, 4) == 88);
	/* the engine's port: not a destination, not a reply port, not in a descriptor or a port array, not to receive on */
	header(g, buf, SEND_BITS, 24, mine, 0, 1);
	CHECK(msg(g, buf, MACH_SEND_MSG, 24, 0, 0, 0) == MACH_SEND_INVALID_DEST);
	header(g, buf, MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, MACH_MSG_TYPE_MAKE_SEND), 24, p, mine, 1);
	CHECK(msg(g, buf, MACH_SEND_MSG, 24, 0, 0, 0) == MACH_SEND_INVALID_REPLY);
	uint32_t n = rich(g, buf, p, mine, big, 100, names);
	CHECK(msg(g, buf, MACH_SEND_MSG, n, 0, 0, 0) == MACH_SEND_INVALID_RIGHT);
	put(g, names, mine, 4);
	n = rich(g, buf, p, q, big, 100, names);
	CHECK(msg(g, buf, MACH_SEND_MSG, n, 0, 0, 0) == MACH_SEND_INVALID_RIGHT);
	CHECK(msg(g, buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 512, p, 10) == MACH_RCV_TIMED_OUT);
	CHECK(msg(g, buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 512, mine, 10) == MACH_RCV_INVALID_NAME);
	CHECK(refs_of(mine, MACH_PORT_RIGHT_SEND) == 1);
	/* outside the window */
	CHECK(msg(g, WIN_SIZE - 16, MACH_SEND_MSG, 24, 0, 0, 0) == MACH_SEND_INVALID_DATA);
	mach_port_deallocate(task, mine);
	mach_port_mod_refs(task, mine, MACH_PORT_RIGHT_RECEIVE, -1);
}

/* trap 47: the header is in the registers; with the vector option the buffers are */
static void msg2_rows(struct gmc *g)
{
	const mach_port_name_t p = guest_port(g);
	const uint64_t buf = gmalloc(4096), rbuf = gmalloc(4096), vec = gmalloc(4096);
	header(g, buf, 0, 0, 0, 0, 0);
	put(g, buf + 24, 0xabcd, 4);
	const uint64_t bits = SEND_BITS, opt = MACH_SEND_MSG | MACH_RCV_MSG | MACH_RCV_TIMEOUT | (2ull << 32);
	CHECK(T(g, 47, buf, opt, bits | 28ull << 32, p, 91ull << 32, (uint64_t)p << 32, 256, 100) == MACH_MSG_SUCCESS);
	CHECK(get(g, buf + 20, 4) == 91 && get(g, buf + 24, 4) == 0xabcd);
	struct { uint64_t data, rcv; uint32_t ssize, rsize; } v = { buf, rbuf, 28, 256 };
	memcpy(host(vec), &v, sizeof v);
	put(g, buf + 24, 0x1234, 4);
	CHECK(T(g, 47, vec, opt | 0x100000000ull, bits | 1ull << 32, p, 92ull << 32, (uint64_t)p << 32, 1, 100) == MACH_MSG_SUCCESS);
	CHECK(get(g, rbuf + 20, 4) == 92 && get(g, rbuf + 24, 4) == 0x1234);
}

static void on_signal(int s) { (void)s; }
struct waiter { struct gmc *g; uint64_t buf; mach_port_name_t p; kern_return_t kr; _Atomic int done; };
static void *wait_msg(void *arg)
{
	struct waiter *w = arg;
	w->kr = msg(w->g, w->buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 256, w->p, 5000);
	w->done = 1;
	return NULL;
}

/* a signal ends a receive with the code the guest's library restarts on */
static void interrupt_rows(struct gmc *g)
{
	struct sigaction sa = { .sa_handler = on_signal };
	sigaction(SIGUSR1, &sa, NULL);
	struct waiter w = { .g = g, .buf = gmalloc(4096), .p = guest_port(g) };
	pthread_t t;
	CHECK(pthread_create(&t, NULL, wait_msg, &w) == 0);
	for (int i = 0; i < 400 && !w.done; i++) {
		usleep(5000);
		pthread_kill(t, SIGUSR1);
	}
	pthread_join(t, NULL);
	CHECK(w.kr == MACH_RCV_INTERRUPTED);
}

struct rpc { struct gmc *g; uint32_t id; int bad; };
static void *rpc_loop(void *arg)
{
	struct rpc *r = arg;
	const uint64_t buf = gmalloc(4096);
	const mach_port_name_t p = guest_port(r->g);
	for (int i = 0; i < 300; i++) {
		header(r->g, buf, SEND_BITS, 28, p, 0, r->id);
		put(r->g, buf + 24, r->id * 1000 + i, 4);
		if (msg(r->g, buf, MACH_SEND_MSG | MACH_RCV_MSG, 28, 256, p, 0) || get(r->g, buf + 24, 4) != r->id * 1000 + i) r->bad++;
	}
	return NULL;
}

static void thread_rows(struct gmc *g)
{
	struct rpc r[3] = { { g, 1, 0 }, { g, 2, 0 }, { g, 3, 0 } };
	pthread_t t[3];
	for (int i = 0; i < 3; i++) CHECK(pthread_create(&t[i], NULL, rpc_loop, &r[i]) == 0);
	for (int i = 0; i < 3; i++) {
		pthread_join(t[i], NULL);
		CHECK(r[i].bad == 0);
	}
}

/* A MIG call as the guest's libsystem_kernel sends it: NDR, then words; the reply lands in the same buffer. */
static kern_return_t mig(struct gmc *g, uint64_t buf, mach_port_name_t to, uint32_t id, const uint32_t *args, unsigned n)
{
	const mach_port_name_t reply = (mach_port_name_t)T(g, 26);
	const uint32_t size = 32 + 4 * n;
	header(g, buf, MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, MACH_MSG_TYPE_MAKE_SEND_ONCE), size, to, reply, id);
	for (unsigned i = 0; i < n; i++) put(g, buf + 32 + 4 * i, args[i], 4);
	return msg(g, buf, MACH_SEND_MSG | MACH_RCV_MSG, size, 512, reply, 0);
}

static void kernel_rows(struct gmc *g)
{
	const uint64_t buf = gmalloc(4096);
	const mach_port_name_t task = mach_task_self(), hostp = (mach_port_name_t)T(g, 29);
	const uint32_t basic[] = { HOST_BASIC_INFO, HOST_BASIC_INFO_COUNT };
	CHECK(mig(g, buf, hostp, 200, basic, 2) == MACH_MSG_SUCCESS);
	CHECK(get(g, buf + 20, 4) == 300 && get(g, buf + 32, 4) == KERN_SUCCESS);
	struct host_basic_info want;
	mach_msg_type_number_t n = HOST_BASIC_INFO_COUNT;
	host_info(hostp, HOST_BASIC_INFO, (host_info_t)&want, &n);
	/* count at 36, then the words */
	CHECK(get(g, buf + 36, 4) == n && get(g, buf + 40, 4) == (uint32_t)want.max_cpus);
	CHECK(get(g, buf + 40 + 12, 4) == (g->abi == GM_ABI_PPC ? CPU_TYPE_POWERPC : CPU_TYPE_X86));
	CHECK(get(g, buf + 40 + 40, 8) == want.max_mem);
	CHECK(mig(g, buf, hostp, 202, NULL, 0) == MACH_MSG_SUCCESS && get(g, buf + 36, 4) == 4096);
	/* a semaphore: made by a message, waited on by traps */
	const uint32_t sem[] = { SYNC_POLICY_FIFO, 1 };
	CHECK(mig(g, buf, task, 3418, sem, 2) == MACH_MSG_SUCCESS && get(g, buf + 20, 4) == 3518 && get(g, buf + 24, 4) == 1);
	const mach_port_name_t s = (mach_port_name_t)get(g, buf + 28, 4);
	CHECK(T(g, 38, s, 1, 0) == KERN_SUCCESS);
	CHECK(T(g, 38, s, 0, 1000) == KERN_OPERATION_TIMED_OUT);
	CHECK(T(g, 33, s) == KERN_SUCCESS && T(g, 36, s) == KERN_SUCCESS);
	semaphore_t mine;
	CHECK(semaphore_create(task, &mine, SYNC_POLICY_FIFO, 0) == KERN_SUCCESS);
	CHECK(T(g, 33, mine) == KERN_INVALID_NAME);
	semaphore_destroy(task, mine);
	const uint32_t which[] = { TASK_BOOTSTRAP_PORT };
	CHECK(mig(g, buf, task, 3409, which, 1) == MACH_MSG_SUCCESS && get(g, buf + 28, 4) != 0);
	CHECK(gmc_kind_of(g, (mach_port_name_t)get(g, buf + 28, 4)) == GMC_BOOTSTRAP);
	const mach_port_name_t p = guest_port(g);
	const uint32_t refs[] = { p, MACH_PORT_RIGHT_SEND };
	CHECK(mig(g, buf, task, 3207, refs, 2) == MACH_MSG_SUCCESS && get(g, buf + 36, 4) == 1);
	const uint32_t limit[] = { p, MACH_PORT_LIMITS_INFO, 1, 11 };
	CHECK(mig(g, buf, task, 3218, limit, 4) == MACH_MSG_SUCCESS && get(g, buf + 32, 4) == KERN_SUCCESS);
	struct mach_port_limits lim = { 0 };
	n = MACH_PORT_LIMITS_INFO_COUNT;
	CHECK(mach_port_get_attributes(task, p, MACH_PORT_LIMITS_INFO, (mach_port_info_t)&lim, &n) == KERN_SUCCESS && lim.mpl_qlimit == 11);
	CHECK(mig(g, buf, task, 3402 /* task_threads */, NULL, 0) == MACH_MSG_SUCCESS);
	CHECK((get(g, buf, 4) & MACH_MSGH_BITS_COMPLEX) && get(g, buf + 20, 4) == 3502 && get(g, buf + 24, 4) == 1);
	const uint32_t ds = g->abi == GM_ABI_X86_64 ? 16 : 12;
	CHECK(get(g, buf + 28 + 11, 1) == MACH_MSG_OOL_PORTS_DESCRIPTOR);
	CHECK(get(g, buf + 28 + (g->abi == GM_ABI_X86_64 ? 12 : 4), 4) == 0);
	CHECK(get(g, buf + 28 + ds + 8, 4) == 0);
}

/* an id the module does not know ends the guest */
static void unknown_rows(struct gmc *g)
{
	const uint64_t buf = gmalloc(4096);
	const pid_t child = fork();
	if (child == 0) {
		struct gmc *mine = guest_mach_new(&gs, g->abi);
		mig(mine, buf, mach_task_self(), 3499 /* unserved */, NULL, 0);
		_exit(0);
	}
	int status = 0;
	CHECK(waitpid(child, &status, 0) == child && WIFEXITED(status) && WEXITSTATUS(status) == 70);
}

/* a guest clock of its own: nanoseconds, starting near zero, as an emulated guest's is not the host's */
static uint64_t g_epoch;
static uint64_t guest_now(void *arg)
{
	(void)arg;
	mach_timebase_info_data_t tb;
	mach_timebase_info(&tb);
	return (uint64_t)((unsigned __int128)mach_absolute_time() * tb.numer / tb.denom) - g_epoch + 1000000;
}

static uint64_t wait_trap(struct gmc *g, uint64_t t)
{
	return g->abi == GM_ABI_X86_64 ? T(g, 90, t) : g->abi == GM_ABI_PPC ? T(g, 90, t >> 32, (uint32_t)t) : T(g, 90, (uint32_t)t, t >> 32);
}

static uint64_t arm_trap(struct gmc *g, mach_port_name_t p, uint64_t t)
{
	return g->abi == GM_ABI_X86_64 ? T(g, 93, p, t) : g->abi == GM_ABI_PPC ? T(g, 93, p, t >> 32, (uint32_t)t) : T(g, 93, p, (uint32_t)t, t >> 32);
}

static void clock_rows(struct gmc *g)
{
	g_epoch = 0;
	g_epoch = guest_now(NULL);
	const struct guest_mach_clock clock = { 1, 1, guest_now, NULL };
	guest_mach_set_clock(g, &clock);
	const uint64_t out = gmalloc(4096), msec = 1000000;
	CHECK(T(g, 89, out) == KERN_SUCCESS && get(g, out, 4) == 1 && get(g, out + 4, 4) == 1);
	uint64_t t0 = guest_now(NULL);
	CHECK(wait_trap(g, t0 + 40 * msec) == KERN_SUCCESS);
	const uint64_t waited = guest_now(NULL) - t0;
	CHECK(waited >= 39 * msec && waited < 2000 * msec);
	const mach_port_name_t p = (mach_port_name_t)T(g, 91);
	t0 = guest_now(NULL);
	CHECK(arm_trap(g, p, t0 + 30 * msec) == KERN_SUCCESS);
	CHECK(msg(g, out, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, 256, p, 2000) == MACH_MSG_SUCCESS);
	CHECK(guest_now(NULL) - t0 >= 29 * msec);
	const uint64_t far = guest_now(NULL) + 60000 * msec;
	CHECK(arm_trap(g, p, far) == KERN_SUCCESS);
	CHECK(T(g, 94, p, out) == KERN_SUCCESS);
	const uint64_t was = get(g, out, 8);
	CHECK(was > far - 100 * msec && was < far + 100 * msec);
	CHECK(T(g, 92, p) == KERN_SUCCESS);
}

static void self_rows(struct gmc *g, enum guest_mach_abi abi)
{
	const mach_port_t task = mach_task_self();
	CHECK(T(g, 28) == task);
	CHECK(T(g, 27) == pthread_mach_thread_np(pthread_self()));
	const mach_port_name_t reply = (mach_port_name_t)T(g, 26);
	mach_port_type_t type = 0;
	CHECK(mach_port_type(task, reply, &type) == KERN_SUCCESS && (type & MACH_PORT_TYPE_RECEIVE));
	CHECK(gmc_kind_of(g, reply) == GMC_PORT);
	CHECK(gmc_kind_of(g, (mach_port_name_t)T(g, 29)) == GMC_HOST);
	/* guest_mach_forget_thread removes GMC_THREAD entries without dropping GMC_PORT. */
	CHECK(guest_mach_owns_port(g, reply));
	guest_mach_forget_thread(g, reply);
	CHECK(guest_mach_owns_port(g, reply));
	mach_port_name_t fake_thr = MACH_PORT_NULL;
	CHECK(mach_port_allocate(task, MACH_PORT_RIGHT_RECEIVE, &fake_thr) == KERN_SUCCESS);
	gmc_give(g, fake_thr, GMC_THREAD);
	CHECK(!guest_mach_owns_port(g, fake_thr));
	guest_mach_forget_thread(g, fake_thr);
	CHECK(gmc_kind_of(g, fake_thr) == GMC_NONE);
	gmc_give(g, fake_thr, GMC_PORT);
	CHECK(guest_mach_owns_port(g, fake_thr));
	CHECK(mach_port_mod_refs(task, fake_thr, MACH_PORT_RIGHT_RECEIVE, -1) == KERN_SUCCESS);
	gmc_prune(g, fake_thr);
	const uint64_t tb = gmalloc(4096);
	CHECK(T(g, 89, tb) == KERN_SUCCESS);
	mach_timebase_info_data_t want;
	mach_timebase_info(&want);
	const uint32_t numer = abi == GM_ABI_PPC ? __builtin_bswap32(rd32(tb)) : rd32(tb);
	CHECK(numer == want.numer);
	CHECK(T(g, 89, tb + 4096 - 4) == KERN_MEMORY_ERROR);
	CHECK(T(g, 59, 0) == 0);
}

int main(void)
{
	gs.win = (uint8_t *)WIN_BASE;
	gs.win_size = WIN_SIZE;
	gs.use_gmem = true;
	gs.allow_shared_fixed = true;
	gs.die_fn = die;
	if (gmem_init(WIN_BASE, WIN_SIZE) || guest_sys_win_init(&gs, 0x10000, WIN_SIZE)) die("no window");
	const enum guest_mach_abi abis[] = { GM_ABI_X86_64, GM_ABI_I386, GM_ABI_PPC };
	for (int i = 0; i < 3; i++) {
		struct gmc *g = guest_mach_new(&gs, abis[i]);
		CHECK(g != NULL);
		self_rows(g, abis[i]);
		port_rows(g);
		vm_rows(g);
		msg_rows(g);
		if (abis[i] == GM_ABI_X86_64) msg2_rows(g);
		interrupt_rows(g);
		thread_rows(g);
		kernel_rows(g);
		unknown_rows(g);
		clock_rows(g);
		guest_mach_free(g);
	}
	printf("guest_mach_calls_unit: %d failed\n", g_fail);
	return g_fail ? 1 : 0;
}
