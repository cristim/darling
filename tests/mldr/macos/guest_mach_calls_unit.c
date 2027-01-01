/* SPDX-License-Identifier: GPL-3.0-only */
/* guest_mach_calls on a real gmem window, without an emulator: the test plays the guest, writing its memory and calling
 * the traps as an engine would, and then asks the host's Mach what really happened. */
#include "gmem.h"
#include "guest_mach_calls.h"
#include "guest_mach_priv.h"

#include <mach/mach.h>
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


static uint64_t trap(struct gmc *g, unsigned nr, uint64_t a0, uint64_t a1, uint64_t a2, uint64_t a3, uint64_t a4,
    uint64_t a5, uint64_t a6, uint64_t a7, uint64_t a8)
{
	const uint64_t a[GMC_ARGS] = { a0, a1, a2, a3, a4, a5, a6, a7, a8 };
	return guest_mach_trap(g, nr, a);
}
#define T(...) T9(__VA_ARGS__, 0, 0, 0, 0, 0, 0, 0, 0, 0)
#define T9(g, nr, a, b, c, d, e, f, h, i, j, ...) trap(g, nr, a, b, c, d, e, f, h, i, j)

static void self_rows(struct gmc *g)
{
	const mach_port_t task = mach_task_self();
	CHECK(T(g, 28) == task);
	CHECK(T(g, 27) == pthread_mach_thread_np(pthread_self()));
	const mach_port_name_t reply = (mach_port_name_t)T(g, 26);
	mach_port_type_t type = 0;
	CHECK(mach_port_type(task, reply, &type) == KERN_SUCCESS && (type & MACH_PORT_TYPE_RECEIVE));
	CHECK(gmc_kind_of(g, reply) == GMC_PORT);
	CHECK(gmc_kind_of(g, (mach_port_name_t)T(g, 29)) == GMC_HOST);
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
		self_rows(g);
		guest_mach_free(g);
	}
	printf("guest_mach_calls_unit: %d failed\n", g_fail);
	return g_fail ? 1 : 0;
}
