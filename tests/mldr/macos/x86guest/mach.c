/* SPDX-License-Identifier: GPL-3.0-only */
/* An x86_64 guest that makes Mach traps itself, as a libsystem_kernel does: memory, a port, a message to itself by
 * mach_msg and by mach_msg2, and a call on the task port. It ends with 0, or with the number of the first step that
 * went wrong. With the argument "unknown" it makes a trap no one serves. No library call but the start. */
typedef unsigned long long u64;
typedef unsigned int u32;

/* words beyond six are on the stack, above where the stub's return address would be */
static u64 trap(u64 nr, u64 a, u64 b, u64 c, u64 d, u64 e, u64 f, u64 g, u64 h)
{
	u64 ret = (1ull << 24) | nr;
	register u64 r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
	__asm__ volatile("subq $24, %%rsp\n\tmovq %7, 8(%%rsp)\n\tmovq %8, 16(%%rsp)\n\tsyscall\n\taddq $24, %%rsp"
	    : "+a"(ret), "+D"(a), "+S"(b), "+d"(c), "+r"(r10), "+r"(r8), "+r"(r9)
	    : "r"(g), "r"(h)
	    : "rcx", "r11", "memory", "cc");
	return ret;
}
#define T(nr, ...) T_(nr, __VA_ARGS__, 0, 0, 0, 0, 0, 0, 0, 0)
#define T_(nr, a, b, c, d, e, f, g, h, ...) \
	trap(nr, (u64)(a), (u64)(b), (u64)(c), (u64)(d), (u64)(e), (u64)(f), (u64)(g), (u64)(h))

struct header { u32 bits, size, remote, local, voucher, id; };
static struct { struct header h; u32 word[60]; } m;

int main(int argc, char **argv)
{
	if (argc > 1 && argv[1][0] == 'u') return (int)T(70, 0);
	const u64 task = T(28, 0);
	if (!task) return 1;
	u64 at = 0;
	if (T(10, task, &at, 0x3000, 1) || !at) return 2;
	volatile u32 *mem = (u32 *)at;
	mem[0] = 7;
	if (mem[0] != 7) return 3;
	u32 port = 0;
	if (T(16, task, 1, &port) || T(21, task, port, port, 20 /* make send */)) return 4;
	/* mach_msg: send and receive, the ninth argument word and on the stack the seventh */
	m.h = (struct header){ 19 /* copy send */, 28, port, 0, 0, 41 };
	m.word[0] = 99;
	if (T(31, &m, 1 | 2 | 0x100, 28, sizeof m, port, 500, 0)) return 5;
	if (m.h.id != 41 || m.word[0] != 99) return 6;
	/* mach_msg2: header in registers, two words on the stack */
	m.word[0] = 98;
	if (T(47, &m, (1 | 2 | 0x100) | (2ull << 32), 19 | 28ull << 32, port, 42ull << 32, (u64)port << 32, sizeof m, 500)) return 7;
	if (m.h.id != 42 || m.word[0] != 98) return 8;
	/* host_page_size, a MIG call on the host port */
	const u32 host = (u32)T(29, 0), reply = (u32)T(26, 0);
	m.h = (struct header){ 19 | 21 << 8 /* make send once */, 24, host, reply, 0, 202 };
	if (T(31, &m, 1 | 2, 24, sizeof m, reply, 0, 0)) return 9;
	if (m.h.id != 302 || m.word[2] != 0 || m.word[3] != 4096) return 10;
	if (T(12, task, at, 0x3000)) return 11;
	return 0;
}
