/* SPDX-License-Identifier: GPL-3.0-only */
/* Minimal freestanding position-independent i386 MH_DYLINKER test stand-in for dyld32.sh.
 * Compiled with -ffreestanding -fno-pic -fno-stack-protector -mno-sse (zero relocations, zero globals). */
#include <stdint.h>

static uint32_t sys_int80_n(uint32_t nr, const uint32_t *a, uint32_t n, uint32_t *cf_out)
{
	uint32_t ret, cf;
	uint32_t buf[6] = { 0, 0, 0, 0, 0, 0 };
	for (uint32_t i = 0; i < n; i++) buf[i] = a[i];
	__asm__ volatile(
		"pushl 20(%2)\n\t"
		"pushl 16(%2)\n\t"
		"pushl 12(%2)\n\t"
		"pushl 8(%2)\n\t"
		"pushl 4(%2)\n\t"
		"pushl 0(%2)\n\t"
		"pushl $0\n\t"
		"int $0x80\n\t"
		"setc %%dl\n\t"
		"movzbl %%dl, %1\n\t"
		"addl $28, %%esp\n\t"
		: "=a"(ret), "=r"(cf)
		: "r"(buf), "a"(nr)
		: "ecx", "edx", "cc", "memory");
	if (cf_out) *cf_out = cf;
	return ret;
}

static uint32_t sys_int80_3(uint32_t nr, uint32_t a0, uint32_t a1, uint32_t a2, uint32_t *cf_out)
{
	uint32_t a[3] = { a0, a1, a2 };
	return sys_int80_n(nr, a, 3u, cf_out);
}

static uint32_t sys_int80_6(uint32_t nr, uint32_t a0, uint32_t a1, uint32_t a2,
                            uint32_t a3, uint32_t a4, uint32_t a5, uint32_t *cf_out)
{
	uint32_t a[6] = { a0, a1, a2, a3, a4, a5 };
	return sys_int80_n(nr, a, 6u, cf_out);
}

static uint64_t sys_thread_selfid(void)
{
	uint32_t lo, hi;
	__asm__ volatile("int $0x80" : "=a"(lo), "=d"(hi) : "a"(372u) : "ecx", "cc", "memory");
	return ((uint64_t)hi << 32) | lo;
}

static uint32_t sys_enter_3(uint32_t nr, uint32_t a0, uint32_t a1, uint32_t a2, uint32_t *cf_out)
{
	uint32_t ret, cf;
	uint32_t a[3] = { a0, a1, a2 };
	__asm__ volatile(
		"pushl 8(%2)\n\t"
		"pushl 4(%2)\n\t"
		"pushl 0(%2)\n\t"
		"pushl $0\n\t"
		"movl %%esp, %%ecx\n\t"
		"call 1f\n\t"
		"1: popl %%edx\n\t"
		"addl $(2f - 1b), %%edx\n\t"
		"sysenter\n\t"
		"2:\n\t"
		"setc %%dl\n\t"
		"movzbl %%dl, %1\n\t"
		"addl $16, %%esp\n\t"
		: "=a"(ret), "=r"(cf)
		: "r"(a), "a"(nr)
		: "ecx", "edx", "cc", "memory");
	if (cf_out) *cf_out = cf;
	return ret;
}

static uint32_t sys_enter_mach1(int32_t trap_no, uint32_t a0)
{
	uint32_t ret;
	__asm__ volatile(
		"pushl %1\n\t"
		"pushl $0\n\t"
		"movl %%esp, %%ecx\n\t"
		"call 1f\n\t"
		"1: popl %%edx\n\t"
		"addl $(2f - 1b), %%edx\n\t"
		"sysenter\n\t"
		"2:\n\t"
		"addl $8, %%esp\n\t"
		: "=a"(ret)
		: "r"(a0), "a"(trap_no)
		: "ecx", "edx", "cc", "memory");
	return ret;
}

static void set_tsd(uint32_t base)
{
	uint32_t ret;
	__asm__ volatile(
		"pushl $0\n\t"
		"pushl %1\n\t"
		"pushl $0\n\t"
		"movl $3, %%eax\n\t"
		"int $0x82\n\t"
		"addl $12, %%esp\n\t"
		: "=a"(ret)
		: "r"(base)
		: "ecx", "edx", "cc", "memory");
	(void)ret;
}

static uint32_t get_gs32(uint32_t off)
{
	uint32_t v;
	__asm__ volatile("movl %%gs:(%1), %0" : "=r"(v) : "r"(off) : "memory");
	return v;
}

static void put_str(const char *s)
{
	uint32_t n = 0;
	while (s[n]) n++;
	(void)sys_int80_3(4u, 1u, (uint32_t)(uintptr_t)s, n, 0);
}

static void put_hex(uint32_t v)
{
	char b[11];
	b[0] = '0'; b[1] = 'x';
	for (int i = 0; i < 8; i++) {
		uint32_t d = (v >> (28 - 4 * i)) & 0xfu;
		b[2 + i] = (char)(d < 10 ? '0' + d : 'a' + d - 10);
	}
	b[10] = 0;
	put_str(b);
}

static void put_nl(void)
{
	char c = '\n';
	(void)sys_int80_3(4u, 1u, (uint32_t)(uintptr_t)&c, 1u, 0);
}

static void put_kv(const char *k, const char *v)
{
	put_str(k); put_str(v); put_nl();
}

static int starts_with(const char *s, const char *p)
{
	while (*p) { if (*s++ != *p++) return 0; }
	return 1;
}

static void exit_raw(uint32_t code)
{
	__asm__ volatile(
		"pushl %0\n\t"
		"pushl $0\n\t"
		"movl $1, %%eax\n\t"
		"int $0x80\n\t"
		"ud2\n\t"
		: : "r"(code) : "eax", "memory");
	__builtin_unreachable();
}

/* Note: called directly from asm entry stub with esp pointing to [mh][argc][argv...][0][envp...][0][apple...][0]. */
void dyld_main(uint32_t *sp)
{
	uint32_t mh_addr = sp[0];
	uint32_t argc = sp[1];
	char **argv = (char **)&sp[2];
	char **envp = argv + argc + 1;
	uint32_t ne = 0;
	while (envp[ne]) ne++;
	char **apple = envp + ne + 1;

	/* 1. Verify start stack layout and env filtering. */
	if (((uint32_t)(uintptr_t)&sp[1] & 15u) != 0) exit_raw(11);
	if (*(uint32_t *)(uintptr_t)mh_addr != 0xfeedfaceu) exit_raw(12);
	if (argc < 1) exit_raw(13);

	char s_eq[4] = { 'o', 'k', '\n', 0 };
	char k_a0[7] = { 'a', 'r', 'g', 'v', '0', '=', 0 };
	char k_a1[7] = { 'a', 'r', 'g', 'v', '1', '=', 0 };
	put_kv(k_a0, argv[0]);
	if (argc > 1) put_kv(k_a1, argv[1]);

	int saw_dyld = 0, saw_unprefixed = 0, saw_exec = 0;
	char p_dyld[6] = { 'D', 'Y', 'L', 'D', '_', 0 };
	char p_gok[7] = { 'G', 'O', 'K', '=', 'y', 'e', 0 };
	char p_ep[17] = { 'e','x','e','c','u','t','a','b','l','e','_','p','a','t','h','=', 0 };
	for (uint32_t i = 0; i < ne; i++) {
		if (starts_with(envp[i], p_dyld)) saw_dyld = 1;
		if (starts_with(envp[i], p_gok) && envp[i][6] == 's' && envp[i][7] == 0) saw_unprefixed = 1;
	}
	for (uint32_t i = 0; apple[i]; i++) {
		if (starts_with(apple[i], p_ep)) {
			put_kv(p_ep, apple[i] + 16);
			saw_exec = 1;
		}
	}
	/* 1b. Check all expected apple[] keys exist. */
	int saw_sg = 0, saw_me = 0, saw_pm = 0, saw_ms = 0;
	char p_sg[6] = { 's','t','a','c','k', 0 };
	char p_me[7] = { 'm','a','l','l','o','c', 0 };
	char p_pm[5] = { 'p','t','r','_', 0 };
	char p_ms[6] = { 'm','a','i','n','_', 0 };
	for (uint32_t i = 0; apple[i]; i++) {
		if (starts_with(apple[i], p_sg)) saw_sg = 1;
		if (starts_with(apple[i], p_me)) saw_me = 1;
		if (starts_with(apple[i], p_pm)) saw_pm = 1;
		if (starts_with(apple[i], p_ms)) saw_ms = 1;
	}
	if (saw_dyld || !saw_unprefixed || !saw_exec || !saw_sg || !saw_me || !saw_pm || !saw_ms) exit_raw(14);

	/* Check make_main_tsd() initial ILP32 %gs:0 and %gs:0x0c before overriding TSD. */
	uint32_t init_self = get_gs32(0), init_port = get_gs32(0x0cu);
	uint32_t i81_self = 0;
	__asm__ volatile("int $0x81" : "=a"(i81_self) : "a"(-27) : "ecx", "edx", "cc", "memory");
	if (!init_self || !init_port || init_port != i81_self) exit_raw(14);

	/* 2. int 0x82 _thread_set_tsd_base + %gs:0 and %gs:0x0c readback. */
	volatile uint32_t tsd[8];
	tsd[0] = 0x11223344u; tsd[1] = 0; tsd[2] = 0; tsd[3] = 0x55667788u;
	set_tsd((uint32_t)(uintptr_t)tsd);
	if (get_gs32(0) != 0x11223344u || get_gs32(0x0cu) != 0x55667788u) exit_raw(15);

	/* 3. sysenter with 0x0c0004 (SYS_write | (12 << 16)) and negative Mach traps. */
	volatile char se_msg[12];
	se_msg[0] = 's'; se_msg[1] = 'y'; se_msg[2] = 's'; se_msg[3] = 'e';
	se_msg[4] = 'n'; se_msg[5] = 't'; se_msg[6] = 'e'; se_msg[7] = 'r';
	se_msg[8] = ' '; se_msg[9] = 'o'; se_msg[10] = 'k'; se_msg[11] = '\n';
	uint32_t cf = 0;
	if (sys_enter_3(0x000c0004u, 1u, (uint32_t)(uintptr_t)se_msg, 12u, &cf) != 12u || cf) exit_raw(16);
	uint32_t task_p = sys_enter_mach1(-28, 0);
	uint32_t reply_p = sys_enter_mach1(-26, 0);
	uint32_t tb[2] = { 0, 0 };
	uint32_t tb_kr = sys_enter_mach1(-89, (uint32_t)(uintptr_t)tb);
	if (!task_p || !reply_p || tb_kr != 0 || !tb[0] || !tb[1]) exit_raw(17);

	/* 4. 32-bit guest_bsd: sysctlbyname, kern.usrstack, hw.pagesize, sigaction, thread_selfid. */
	char name_m[11] = { 'h','w','.','m','a','c','h','i','n','e', 0 };
	char val_m[16] = { 0 };
	uint32_t len = sizeof val_m;
	uint32_t r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_m, 10u, (uint32_t)(uintptr_t)val_m,
	                         (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 5u || val_m[0] != 'i' || val_m[1] != '3' ||
	    val_m[2] != '8' || val_m[3] != '6' || val_m[4] != 0) exit_raw(18);
	/* size-only probe and short buffer ENOMEM (12) */
	len = 0;
	r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_m, 10u, 0, (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 5u) exit_raw(24);
	len = 2u;
	r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_m, 10u, (uint32_t)(uintptr_t)val_m, (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (!cf || r != 12u || len != 2u) exit_raw(25);
	/* name2oid {0, 3} -> {6, 1} */
	int32_t mib_n2o[2] = { 0, 3 }, oid[2] = { 0, 0 };
	len = sizeof oid;
	r = sys_int80_6(202u, (uint32_t)(uintptr_t)mib_n2o, 2u, (uint32_t)(uintptr_t)oid,
	                (uint32_t)(uintptr_t)&len, (uint32_t)(uintptr_t)name_m, 10u, &cf);
	if (cf || r != 0 || len != 8u || oid[0] != 6 || oid[1] != 1) exit_raw(26);
	/* sysctlbyname hw.pagesize / hw.cachelinesize return 8 bytes; compat MIB returns 4 bytes */
	char name_p[12] = { 'h','w','.','p','a','g','e','s','i','z','e', 0 };
	uint64_t pg64 = 0, cl64 = 0;
	len = 8u;
	r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_p, 11u, (uint32_t)(uintptr_t)&pg64, (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 8u || pg64 != 4096u) exit_raw(27);
	char name_c[17] = { 'h','w','.','c','a','c','h','e','l','i','n','e','s','i','z','e', 0 };
	len = 8u;
	r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_c, 16u, (uint32_t)(uintptr_t)&cl64, (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 8u || cl64 != 64u) exit_raw(28);
	int32_t mib_cl[2] = { 6, 16 };
	uint32_t cl32 = 0;
	len = 4u;
	r = sys_int80_6(202u, (uint32_t)(uintptr_t)mib_cl, 2u, (uint32_t)(uintptr_t)&cl32, (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 4u || cl32 != 64u) exit_raw(29);
	/* sigprocmask, csops, madvise, proc_info */
	uint32_t smask = 0x10u, omask = 0;
	r = sys_int80_3(48u, 1u, (uint32_t)(uintptr_t)&smask, (uint32_t)(uintptr_t)&omask, &cf);
	if (cf || r != 0) exit_raw(30);
	uint32_t pid = 0;
	__asm__ volatile("int $0x80" : "=a"(pid) : "a"(20u) : "ecx", "edx", "cc");
	uint32_t csflags = 7u, cs_a[4] = { pid, 0u, (uint32_t)(uintptr_t)&csflags, 4u };
	r = sys_int80_n(169u, cs_a, 4u, &cf);
	if (cf || r != 0 || csflags != 0u) exit_raw(31);
	r = sys_int80_3(75u, ((uint32_t)(uintptr_t)tsd) & ~0xfffu, 0x1000u, 0u, &cf);
	if (cf || r != 0) exit_raw(32);
	char pathbuf[256];
	pathbuf[0] = 0;
	uint32_t pi_a[7] = { 2u, pid, 11u, 0u, 0u, (uint32_t)(uintptr_t)pathbuf, sizeof pathbuf };
	__asm__ volatile("pushl 24(%2)\n\tpushl 20(%2)\n\tpushl 16(%2)\n\tpushl 12(%2)\n\tpushl 8(%2)\n\tpushl 4(%2)\n\tpushl 0(%2)\n\tpushl $0\n\tint $0x80\n\tsetc %%dl\n\tmovzbl %%dl,%1\n\taddl $32,%%esp"
	                 : "=a"(r), "=r"(cf) : "r"(pi_a), "a"(336u) : "ecx", "edx", "cc", "memory");
	if (cf || r != 0 || pathbuf[0] != '/') exit_raw(33);

	int32_t mib_us[2] = { 1, 35 };
	uint32_t us = 0;
	len = 4u;
	r = sys_int80_6(202u, (uint32_t)(uintptr_t)mib_us, 2u, (uint32_t)(uintptr_t)&us,
	                (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 4u || us != 0xB0100000u) exit_raw(19);

	int32_t mib_pg[2] = { 6, 7 };
	uint32_t pg = 0;
	len = 4u;
	r = sys_int80_6(202u, (uint32_t)(uintptr_t)mib_pg, 2u, (uint32_t)(uintptr_t)&pg,
	                (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 4u || pg != 4096u) exit_raw(20);

	uint32_t nsa[4] = { 0x12345678u, 0x1000u, 0x0010u, 0x0040u };
	uint32_t osa[3] = { 0, 0, 0 };
	r = sys_int80_3(46u, 30u, (uint32_t)(uintptr_t)nsa, 0, &cf);
	if (cf || r != 0) exit_raw(21);
	r = sys_int80_3(46u, 30u, 0, (uint32_t)(uintptr_t)osa, &cf);
	if (cf || r != 0 || osa[0] != 0x12345678u || osa[1] != 0x0010u || osa[2] != 0x0040u) exit_raw(22);

	/* 32-bit SYS_fstatat64 (470): 108-byte struct stat64, bad flag EINVAL, out-of-window ub EFAULT. */
	char path_devnull[10] = { '/','d','e','v','/','n','u','l','l', 0 };
	uint8_t st32[108];
	for (uint32_t i = 0; i < sizeof st32; i++) st32[i] = 0;
	uint32_t fa_a[4] = { 0xfffffffeu, (uint32_t)(uintptr_t)path_devnull, (uint32_t)(uintptr_t)st32, 0u };
	r = sys_int80_n(470u, fa_a, 4u, &cf);
	uint16_t st_mode = (uint16_t)st32[4] | ((uint16_t)st32[5] << 8);
	uint16_t st_nlink = (uint16_t)st32[6] | ((uint16_t)st32[7] << 8);
	uint32_t st_rdev = (uint32_t)st32[24] | ((uint32_t)st32[25] << 8) | ((uint32_t)st32[26] << 16) | ((uint32_t)st32[27] << 24);
	if (cf || r != 0 || (st_mode & 0170000u) != 0020000u || st_nlink < 1u || st_rdev == 0u) exit_raw(34);
	fa_a[3] = 0x0200u;
	r = sys_int80_n(470u, fa_a, 4u, &cf);
	if (!cf || r != 22u) exit_raw(35);
	fa_a[2] = 0xffffffc0u;
	fa_a[3] = 0u;
	r = sys_int80_n(470u, fa_a, 4u, &cf);
	if (!cf || r != 14u) exit_raw(36);

	/* 32-bit kqueue (362), kevent (363), kevent64 (369), and kevent_qos (374). Use separate kqueue fds (XNU forbids mixing flavors). */
	uint32_t kq1 = sys_int80_n(362u, 0, 0u, &cf);
	if (cf || (int32_t)kq1 < 0) exit_raw(37);
	struct { uint32_t ident; int16_t filter; uint16_t flags; uint32_t fflags; int32_t data; uint32_t udata; } ch32[2], ev32[2];
	int32_t ts0[2] = { 0, 0 }, ts_neg[2] = { -1, 0 };
	ch32[0].ident = 1u; ch32[0].filter = -14; ch32[0].flags = 0x0051u; ch32[0].fflags = 0u; ch32[0].data = 0; ch32[0].udata = 0x1234u;
	ch32[1].ident = 4u; ch32[1].filter = -14; ch32[1].flags = 0x0051u; ch32[1].fflags = 0u; ch32[1].data = 0; ch32[1].udata = 0x4321u;
	ev32[0].ident = 0u; ev32[0].filter = 0; ev32[0].flags = 0u; ev32[0].fflags = 0u; ev32[0].data = 99; ev32[0].udata = 0u;
	ev32[1].ident = 0u; ev32[1].filter = 0; ev32[1].flags = 0u; ev32[1].fflags = 0u; ev32[1].data = 99; ev32[1].udata = 0u;
	r = sys_int80_6(363u, kq1, (uint32_t)(uintptr_t)ch32, 2u, (uint32_t)(uintptr_t)ev32, 2u, (uint32_t)(uintptr_t)ts0, &cf);
	if (cf || r != 2u || ev32[0].ident != 1u || ev32[0].filter != -14 || !(ev32[0].flags & 0x4000u) || ev32[0].data != 0 || ev32[0].udata != 0x1234u || ev32[1].ident != 4u || ev32[1].data != 0 || ev32[1].udata != 0x4321u) exit_raw(38); /* arch-lint: not-page */
	r = sys_int80_6(363u, kq1, (uint32_t)(uintptr_t)ch32, 0u, (uint32_t)(uintptr_t)ev32, 1u, (uint32_t)(uintptr_t)ts_neg, &cf);
	if (!cf || r != 22u) exit_raw(41);
	r = sys_int80_6(363u, 99u, 0u, 0u, 0u, 0u, 0u, &cf);
	if (!cf || r != 9u) exit_raw(43);
	(void)sys_int80_n(6u, &kq1, 1u, &cf);

	uint32_t kq2 = sys_int80_n(362u, 0, 0u, &cf);
	if (cf || (int32_t)kq2 < 0) exit_raw(37);
	struct { uint64_t ident; int16_t filter; uint16_t flags; uint32_t fflags; int64_t data; uint64_t udata; uint64_t ext[2]; } ch64, ev64;
	ch64.ident = 2u; ch64.filter = -7; ch64.flags = 0x0051u; ch64.fflags = 0x0108u; ch64.data = 0; ch64.udata = 0x5678u; ch64.ext[0] = 0; ch64.ext[1] = 0;
	ev64.ident = 0u; ev64.filter = 0; ev64.flags = 0u; ev64.fflags = 0u; ev64.data = 99; ev64.udata = 0u; ev64.ext[0] = 0; ev64.ext[1] = 0;
	uint32_t k64_a[7] = { kq2, (uint32_t)(uintptr_t)&ch64, 1u, (uint32_t)(uintptr_t)&ev64, 1u, 0u, (uint32_t)(uintptr_t)ts0 };
	__asm__ volatile("pushl 24(%2)\n\tpushl 20(%2)\n\tpushl 16(%2)\n\tpushl 12(%2)\n\tpushl 8(%2)\n\tpushl 4(%2)\n\tpushl 0(%2)\n\tpushl $0\n\tint $0x80\n\tsetc %%dl\n\tmovzbl %%dl,%1\n\taddl $32,%%esp"
	                 : "=a"(r), "=r"(cf) : "r"(k64_a), "a"(369u) : "ecx", "edx", "cc", "memory");
	if (cf || r != 1u || ev64.ident != 2u || ev64.filter != -7 || !(ev64.flags & 0x4000u) || ev64.data != 0 || ev64.udata != 0x5678u) exit_raw(39); /* arch-lint: not-page */
	k64_a[6] = (uint32_t)(uintptr_t)ts_neg;
	k64_a[2] = 0u;
	__asm__ volatile("pushl 24(%2)\n\tpushl 20(%2)\n\tpushl 16(%2)\n\tpushl 12(%2)\n\tpushl 8(%2)\n\tpushl 4(%2)\n\tpushl 0(%2)\n\tpushl $0\n\tint $0x80\n\tsetc %%dl\n\tmovzbl %%dl,%1\n\taddl $32,%%esp"
	                 : "=a"(r), "=r"(cf) : "r"(k64_a), "a"(369u) : "ecx", "edx", "cc", "memory");
	if (!cf || r != 22u) exit_raw(44);
	(void)sys_int80_n(6u, &kq2, 1u, &cf);

	uint32_t kq3 = sys_int80_n(362u, 0, 0u, &cf);
	if (cf || (int32_t)kq3 < 0) exit_raw(37);
	struct { uint64_t ident; int16_t filter; uint16_t flags; int32_t qos; uint64_t udata; uint32_t fflags; uint32_t xflags; int64_t data; uint64_t ext[4]; } chq, evq;
	uint8_t *p = (uint8_t *)&chq; for (uint32_t i = 0; i < sizeof chq; i++) p[i] = 0;
	p = (uint8_t *)&evq; for (uint32_t i = 0; i < sizeof evq; i++) p[i] = 0;
	chq.ident = 3u; chq.filter = -14; chq.flags = 0x0051u; chq.udata = 0x9abcu;
	evq.data = 99;
	uint8_t dbuf[64];
	for (uint32_t i = 0; i < sizeof dbuf; i++) dbuf[i] = 0;
	uint32_t avail32 = sizeof dbuf;
	uint32_t kq_a[8] = { kq3, (uint32_t)(uintptr_t)&chq, 1u, (uint32_t)(uintptr_t)&evq, 1u, (uint32_t)(uintptr_t)dbuf, (uint32_t)(uintptr_t)&avail32, 0u };
	__asm__ volatile("pushl 28(%2)\n\tpushl 24(%2)\n\tpushl 20(%2)\n\tpushl 16(%2)\n\tpushl 12(%2)\n\tpushl 8(%2)\n\tpushl 4(%2)\n\tpushl 0(%2)\n\tpushl $0\n\tint $0x80\n\tsetc %%dl\n\tmovzbl %%dl,%1\n\taddl $36,%%esp"
	                 : "=a"(r), "=r"(cf) : "r"(kq_a), "a"(374u) : "ecx", "edx", "cc", "memory");
	if (cf || r != 1u || evq.ident != 3u || evq.filter != -14 || !(evq.flags & 0x4000u) || evq.data != 0 || evq.udata != 0x9abcu) exit_raw(40); /* arch-lint: not-page */
	if (avail32 != sizeof dbuf) exit_raw(40);
	kq_a[6] = 0xffffffc0u;
	__asm__ volatile("pushl 28(%2)\n\tpushl 24(%2)\n\tpushl 20(%2)\n\tpushl 16(%2)\n\tpushl 12(%2)\n\tpushl 8(%2)\n\tpushl 4(%2)\n\tpushl 0(%2)\n\tpushl $0\n\tint $0x80\n\tsetc %%dl\n\tmovzbl %%dl,%1\n\taddl $36,%%esp"
	                 : "=a"(r), "=r"(cf) : "r"(kq_a), "a"(374u) : "ecx", "edx", "cc", "memory");
	if (!cf || r != 14u) exit_raw(45);
	(void)sys_int80_n(6u, &kq3, 1u, &cf);

	/* kern.boottime (1.21) via SYS_sysctl (202) and SYS_sysctlbyname (274): 8-byte ILP32 timeval */
	int32_t mib_bt[2] = { 1, 21 }, tv32[2] = { 0, -1 }, tv32_n[2] = { 0, -1 };
	len = sizeof tv32;
	r = sys_int80_6(202u, (uint32_t)(uintptr_t)mib_bt, 2u, (uint32_t)(uintptr_t)tv32,
	                (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 8u || tv32[0] <= 1577836800 || tv32[1] < 0 || tv32[1] >= 1000000) exit_raw(46);
	char name_bt[14] = { 'k','e','r','n','.','b','o','o','t','t','i','m','e', 0 };
	len = sizeof tv32_n;
	r = sys_int80_6(274u, (uint32_t)(uintptr_t)name_bt, 13u, (uint32_t)(uintptr_t)tv32_n,
	                (uint32_t)(uintptr_t)&len, 0, 0, &cf);
	if (cf || r != 0 || len != 8u || tv32_n[0] != tv32[0] || tv32_n[1] != tv32[1]) exit_raw(47);

	uint64_t tid = sys_thread_selfid();
	if (tid == 0) exit_raw(23);
	char k_tid[5] = { 't','i','d','=', 0 };
	put_str(k_tid); put_hex((uint32_t)(tid >> 32)); put_hex((uint32_t)tid); put_nl();
	put_str(s_eq);
	exit_raw(42);
}

__asm__(
	".text\n"
	".globl _start\n"
	"_start:\n"
	"  movl %esp, %eax\n"
	"  andl $-16, %esp\n"
	"  subl $12, %esp\n"
	"  pushl %eax\n"
	"  call _dyld_main\n"
	"  ud2\n"
);
