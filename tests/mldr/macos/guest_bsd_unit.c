/* SPDX-License-Identifier: GPL-3.0-only */
/* Unit tests for guest_bsd.h LE64, LE32, and BE32 (PPC32) sysctl handling and kern.boottime (1.21). */
#include <errno.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "guest_bsd.h"

static uint8_t g_mem[0x10000];
static struct guest_sys g_gs;
static int g_died;

static void die(const char *fmt, ...)
{
	va_list ap;
	va_start(ap, fmt);
	vfprintf(stderr, fmt, ap);
	va_end(ap);
	fputc('\n', stderr);
	g_died = 1;
}

long gmem_pin(uint64_t addr, uint64_t len, unsigned access) { (void)addr; (void)len; (void)access; return 0; }
long gmem_check(uint64_t addr, uint64_t len, unsigned access) { (void)addr; (void)len; (void)access; return 0; }
long gmem_map(uint64_t addr, uint64_t len, unsigned prot, unsigned flags, long fd, long off)
{
	(void)addr; (void)len; (void)prot; (void)flags; (void)fd; (void)off;
	return 0;
}
long gmem_unmap(uint64_t addr, uint64_t len) { (void)addr; (void)len; return 0; }
long gmem_protect(uint64_t addr, uint64_t len, unsigned prot) { (void)addr; (void)len; (void)prot; return 0; }
long gmem_query(uint64_t addr) { (void)addr; return 0; }
long gmem_host_sync(uint64_t addr, uint64_t len, int use_union) { (void)addr; (void)len; (void)use_union; return 0; }
long gmem_span_state(uint64_t addr, uint64_t len) { (void)addr; (void)len; return 0; }
void gmem_unpin(uint64_t addr, uint64_t len) { (void)addr; (void)len; }

static uint64_t put_bytes(uint64_t off, const void *src, size_t n)
{
	memcpy(g_mem + off, src, n);
	return off;
}

static uint32_t get_u32(uint64_t off, bool be)
{
	uint32_t v = 0;
	memcpy(&v, g_mem + off, 4);
	return be ? __builtin_bswap32(v) : v;
}

static uint64_t get_u64(uint64_t off, bool be)
{
	uint64_t v = 0;
	memcpy(&v, g_mem + off, 8);
	return be ? __builtin_bswap64(v) : v;
}

static uint64_t put_u32(uint64_t off, uint32_t v, bool be)
{
	v = be ? __builtin_bswap32(v) : v;
	return put_bytes(off, &v, 4);
}

static uint64_t put_u64(uint64_t off, uint64_t v, bool be)
{
	v = be ? __builtin_bswap64(v) : v;
	return put_bytes(off, &v, 8);
}

static uint64_t put_mib(uint64_t off, int32_t m0, int32_t m1, bool be)
{
	put_u32(off, (uint32_t)m0, be);
	put_u32(off + 4, (uint32_t)m1, be);
	return off;
}

#define CHECK(c) do { if (!(c)) { fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #c); return 1; } } while (0)

int main(void)
{
	g_gs.win = g_mem;
	g_gs.win_size = sizeof g_mem;
	g_gs.die_fn = die;

	/* Query host ground truth once */
	struct timeval host_bt = { 0 };
	size_t sz = sizeof host_bt;
	CHECK(sysctlbyname("kern.boottime", &host_bt, &sz, NULL, 0) == 0 && sz == sizeof host_bt);
	uint32_t host_ncpu = 0;
	sz = sizeof host_ncpu;
	CHECK(sysctlbyname("hw.ncpu", &host_ncpu, &sz, NULL, 0) == 0 && sz == 4);
	uint64_t host_mem = 0;
	sz = sizeof host_mem;
	CHECK(sysctlbyname("hw.memsize", &host_mem, &sz, NULL, 0) == 0 && sz == 8);

	/* 1. LE64 */
	struct guest_bsd b64 = { .gs = &g_gs, .is32 = false, .be = false, .usrstack = 0x7ff000000ull };
	const char *n_bt = "kern.boottime";
	const char *n_pv = "kern.osproductversion";
	const char *n_ct = "hw.cputype";
	const char *n_cs = "hw.cpusubtype";
	const char *n_64 = "hw.cpu64bit_capable";
	const char *n_s2 = "hw.optional.sse2";
	const char *n_s3 = "hw.optional.sse3";
	const char *n_pg = "hw.pagesize";
	const char *n_cl = "hw.cachelinesize";
	const char *n_nc = "hw.ncpu";
	const char *n_ms = "hw.memsize";

	uint64_t mib_bt = put_mib(0x100, 1, 21, false);
	uint64_t buf = 0x200, lenp = 0x300;
	/* size-only probe and oversized oldlenp truncation */
	put_u64(lenp, 0, false);
	uint64_t a_bt64_sz[6] = { mib_bt, 2, 0, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&b64, a_bt64_sz) == 0 && get_u64(lenp, false) == 16);
	memset(g_mem + buf, 0xaa, 64);
	put_u64(lenp, 32, false);
	uint64_t a_bt64[6] = { mib_bt, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&b64, a_bt64) == 0);
	CHECK(get_u64(lenp, false) == 16);
	CHECK((int64_t)get_u64(buf, false) == (int64_t)host_bt.tv_sec);
	CHECK(get_u32(buf + 8, false) == (uint32_t)host_bt.tv_usec && get_u32(buf + 12, false) == 0);
	/* old != 0 && oldlenp == 0 -> EFAULT */
	uint64_t a_bt64_ef[6] = { mib_bt, 2, buf, 0, 0, 0 };
	CHECK(guest_bsd_sysctl(&b64, a_bt64_ef) == EFAULT);

	uint64_t mib_n2o = put_mib(0x110, 0, 3, false);
	uint64_t nm_bt = put_bytes(0x400, n_bt, strlen(n_bt));
	put_u64(lenp, 8, false);
	uint64_t a_n2o64[6] = { mib_n2o, 2, buf, lenp, nm_bt, strlen(n_bt) };
	CHECK(guest_bsd_sysctl(&b64, a_n2o64) == 0);
	CHECK(get_u64(lenp, false) == 8 && get_u32(buf, false) == 1 && get_u32(buf + 4, false) == 21);

	/* EPERM for both single-nonzero a[4] and a[5] */
	uint64_t a_perm64_4[6] = { mib_bt, 2, buf, lenp, nm_bt, 0 };
	uint64_t a_perm64_5[6] = { mib_bt, 2, buf, lenp, 0, 4 };
	CHECK(guest_bsd_sysctl(&b64, a_perm64_4) == EPERM);
	CHECK(guest_bsd_sysctl(&b64, a_perm64_5) == EPERM);

	/* 2. LE32 */
	struct guest_bsd b32 = { .gs = &g_gs, .is32 = true, .be = false, .usrstack = 0xb0100000ull };
	put_u32(lenp, 0, false);
	uint64_t a_bt32_sz[6] = { mib_bt, 2, 0, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&b32, a_bt32_sz) == 0 && get_u32(lenp, false) == 8);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 32, false);
	uint64_t a_bt32[6] = { mib_bt, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&b32, a_bt32) == 0);
	CHECK(get_u32(lenp, false) == 8);
	CHECK(get_u32(buf, false) == (uint32_t)host_bt.tv_sec && get_u32(buf + 4, false) == (uint32_t)host_bt.tv_usec);

	uint64_t mib_ma = put_mib(0x120, 6, 1, false);
	put_u32(lenp, 16, false);
	uint64_t a_ma32[6] = { mib_ma, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&b32, a_ma32) == 0);
	CHECK(get_u32(lenp, false) == 5 && strcmp((char *)(g_mem + buf), "i386") == 0);

	put_u32(lenp, 4, false);
	CHECK(guest_bsd_sysctl(&b32, a_bt32) == ENOMEM);
	CHECK(get_u32(lenp, false) == 4);

	/* 3. BE32 (PPC32) */
	struct guest_bsd bp = { .gs = &g_gs, .is32 = true, .be = true, .usrstack = 0xf0000000ull };
	uint64_t bmib_n2o = put_mib(0x130, 0, 3, true);
	uint64_t nm_pv = put_bytes(0x440, n_pv, strlen(n_pv));
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 8, true);
	uint64_t a_bp_n2o[6] = { bmib_n2o, 2, buf, lenp, nm_pv, strlen(n_pv) };
	CHECK(guest_bsd_sysctl(&bp, a_bp_n2o) == 0);
	CHECK(get_u32(lenp, true) == 8);
	int32_t oid0 = (int32_t)get_u32(buf, true), oid1 = (int32_t)get_u32(buf + 4, true);
	CHECK(oid0 == GUEST_BSD_MIB_OWN && oid1 >= 0);

	uint64_t bmib_pv = put_mib(0x140, oid0, oid1, true);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 32, true);
	uint64_t a_bp_pv[6] = { bmib_pv, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_pv) == 0);
	CHECK(get_u32(lenp, true) == strlen(GUEST_BSD_PRODUCT) + 1);
	CHECK(strcmp((char *)(g_mem + buf), GUEST_BSD_PRODUCT) == 0);

	uint64_t bmib_bt = put_mib(0x150, 1, 21, true);
	put_u32(lenp, 0, true);
	uint64_t a_bp_bt_sz[6] = { bmib_bt, 2, 0, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_bt_sz) == 0 && get_u32(lenp, true) == 8);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 32, true);
	uint64_t a_bp_bt[6] = { bmib_bt, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_bt) == 0);
	CHECK(get_u32(lenp, true) == 8);
	CHECK(get_u32(buf, true) == (uint32_t)host_bt.tv_sec && get_u32(buf + 4, true) == (uint32_t)host_bt.tv_usec);

	uint64_t bmib_ma = put_mib(0x160, 6, 1, true);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 32, true);
	uint64_t a_bp_ma[6] = { bmib_ma, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_ma) == 0);
	CHECK(get_u32(lenp, true) == strlen("Power Macintosh") + 1);
	CHECK(strcmp((char *)(g_mem + buf), "Power Macintosh") == 0);

	uint64_t bmib_vu = put_mib(0x170, 6, 13, true);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 4, true);
	uint64_t a_bp_vu[6] = { bmib_vu, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_vu) == 0 && get_u32(lenp, true) == 4 && get_u32(buf, true) == 0);

	uint64_t bmib_pg = put_mib(0x180, 6, 7, true);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 4, true);
	uint64_t a_bp_pg[6] = { bmib_pg, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_pg) == 0 && get_u32(lenp, true) == 4 && get_u32(buf, true) == 4096u);
	uint64_t nm_pg = put_bytes(0x480, n_pg, strlen(n_pg));
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 8, true);
	uint64_t a_bp_pgn[6] = { nm_pg, strlen(n_pg), buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctlbyname(&bp, a_bp_pgn) == 0 && get_u32(lenp, true) == 8 && get_u64(buf, true) == 4096u);

	uint64_t bmib_cl = put_mib(0x190, 6, 16, true);
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 4, true);
	uint64_t a_bp_cl[6] = { bmib_cl, 2, buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_cl) == 0 && get_u32(lenp, true) == 4 && get_u32(buf, true) == 32u);
	uint64_t nm_cl = put_bytes(0x4c0, n_cl, strlen(n_cl));
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 8, true);
	uint64_t a_bp_cln[6] = { nm_cl, strlen(n_cl), buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctlbyname(&bp, a_bp_cln) == 0 && get_u32(lenp, true) == 8 && get_u64(buf, true) == 32u);

	/* BE32 GB_HOST32 (hw.ncpu) and GB_HOST64 (hw.memsize) */
	uint64_t nm_nc = put_bytes(0x4e0, n_nc, strlen(n_nc));
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 4, true);
	uint64_t a_bp_nc[6] = { nm_nc, strlen(n_nc), buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctlbyname(&bp, a_bp_nc) == 0 && get_u32(lenp, true) == 4 && get_u32(buf, true) == host_ncpu);
	uint64_t nm_ms = put_bytes(0x4f0, n_ms, strlen(n_ms));
	memset(g_mem + buf, 0xaa, 64);
	put_u32(lenp, 8, true);
	uint64_t a_bp_ms[6] = { nm_ms, strlen(n_ms), buf, lenp, 0, 0 };
	CHECK(guest_bsd_sysctlbyname(&bp, a_bp_ms) == 0 && get_u32(lenp, true) == 8 && get_u64(buf, true) == host_mem);

	const struct { const char *name; uint32_t want; } hw[] = {
		{ n_ct, 18u }, { n_cs, 9u }, { n_64, 0u }, { n_s2, 0u }, { n_s3, 0u },
	};
	for (unsigned i = 0; i < 5; i++) {
		uint64_t nm = put_bytes(0x500, hw[i].name, strlen(hw[i].name));
		memset(g_mem + buf, 0xaa, 64);
		put_u32(lenp, 4, true);
		uint64_t a[6] = { nm, strlen(hw[i].name), buf, lenp, 0, 0 };
		CHECK(guest_bsd_sysctlbyname(&bp, a) == 0 && get_u32(lenp, true) == 4 && get_u32(buf, true) == hw[i].want);
	}

	uint64_t a_bp_perm4[6] = { bmib_vu, 2, buf, lenp, nm_pv, 0 };
	uint64_t a_bp_perm5[6] = { bmib_vu, 2, buf, lenp, 0, 4 };
	CHECK(guest_bsd_sysctl(&bp, a_bp_perm4) == EPERM);
	CHECK(guest_bsd_sysctl(&bp, a_bp_perm5) == EPERM);
	put_u32(lenp, 2, true);
	CHECK(guest_bsd_sysctl(&bp, a_bp_bt) == ENOMEM && get_u32(lenp, true) == 2);

	CHECK(g_died == 0);
	puts("guest_bsd_unit: ok");
	return 0;
}
