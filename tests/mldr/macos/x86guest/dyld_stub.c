// SPDX-License-Identifier: GPL-3.0-only
// A stand-in for an x86_64 dynamic linker: prints what the kernel's start stack holds, then enters the program as dyld does
// (LC_UNIXTHREAD on the stack, LC_MAIN with main's arguments). It is mapped with a slide and nothing rebases or binds it,
// so it has no pointers in data and no imports.
typedef unsigned long long u64;
typedef unsigned int u32;

__asm__(".globl __dyld_start\n"
	"__dyld_start:\n"
	"	orq %rax,%rbx\n	orq %rcx,%rbx\n	orq %rdx,%rbx\n	orq %rsi,%rbx\n	orq %rdi,%rbx\n	orq %rbp,%rbx\n"
	"	orq %r8,%rbx\n	orq %r9,%rbx\n	orq %r10,%rbx\n	orq %r11,%rbx\n	orq %r12,%rbx\n	orq %r13,%rbx\n"
	"	orq %r14,%rbx\n	orq %r15,%rbx\n"
	"	movq %rsp,%rdi\n	movq %rbx,%rsi\n	andq $-16,%rsp\n	callq _stub_main\n	ud2\n"
	/* the linker asks for the name even where nothing binds lazily */
	".globl dyld_stub_binder\n"
	"dyld_stub_binder:\n	ud2\n");

static long sys3(long nr, u64 a, u64 b, u64 c)
{
	long r;
	__asm__ volatile("syscall" : "=a"(r), "+d"(c) : "a"(0x2000000 | nr), "D"(a), "S"(b) : "rcx", "r11", "memory", "cc");
	return r;
}

static unsigned len(const char *s) { unsigned n = 0; while (s[n]) n++; return n; }
static void say(const char *s) { sys3(4, 1, (u64)s, len(s)); }
static void num(u64 v)
{
	char b[24]; int n = sizeof b;
	b[--n] = 0;
	do { b[--n] = (char)('0' + v % 10); v /= 10; } while (v);
	say(b + n);
}
static void line(const char *k, u64 v) { say(k); num(v); say("\n"); }
static int starts(const char *s, const char *p) { while (*p) if (*s++ != *p++) return 0; return 1; }
/* the value after "key=0x", and *end at the first character after it */
static u64 hex(const char *s, const char **end)
{
	u64 v = 0;
	if (!starts(s, "0x")) { *end = s; return 0; }
	for (s += 2;; s++) {
		if (*s >= '0' && *s <= '9') v = v * 16 + (u64)(*s - '0');
		else if (*s >= 'a' && *s <= 'f') v = v * 16 + (u64)(*s - 'a' + 10);
		else break;
	}
	*end = s;
	return v;
}

#define STACK_TOP 0x200100000ull
#define STACK_SIZE (8ull << 20)

struct seg { u32 cmd, size; char name[16]; u64 vmaddr, vmsize, fileoff, filesize; };

void stub_main(u64 *sp, u64 regs)
{
	line("registers ", regs);
	line("argc_align ", (u64)(sp + 1) & 15);
	const unsigned char *mh = (const unsigned char *)sp[0];
	const u32 *h = (const u32 *)mh;
	line("mh_magic_ok ", h[0] == 0xfeedfacfu);
	line("mh_filetype ", h[3]);
	const u64 argc = sp[1];
	char **argv = (char **)(sp + 2), **envp = argv + argc + 1, **apple = envp;
	line("argc ", argc);
	int in_stack = 1;
	for (u64 i = 0; i < argc; i++) {
		say("argv "); say(argv[i]); say("\n");
		in_stack &= (u64)argv[i] > (u64)sp && (u64)argv[i] < STACK_TOP;
	}
	line("argv_end ", argv[argc] == 0);
	u64 dyld_vars = 0;
	for (; *apple; apple++) {
		in_stack &= (u64)*apple > (u64)sp && (u64)*apple < STACK_TOP;
		dyld_vars += starts(*apple, "DYLD_");
		if (starts(*apple, "DT_")) { say("env "); say(*apple); say("\n"); }
	}
	apple++;
	line("env_dyld ", dyld_vars);
	for (char **a = apple; *a; a++) {
		const char *v = *a, *e;
		in_stack &= (u64)v > (u64)sp && (u64)v < STACK_TOP;
		if (starts(v, "executable_path=")) {
			say("apple "); say(v); say("\n");
		} else if (starts(v, "stack_guard=")) {
			const u64 g = hex(v + 12, &e);
			line("apple stack_guard ", !*e && g != 0 && !(g & 0xff));
		} else if (starts(v, "malloc_entropy=")) {
			const u64 x = hex(v + 15, &e);
			const u64 y = *e == ',' ? hex(e + 1, &e) : 0;
			line("apple malloc_entropy ", !*e && x != 0 && y != 0 && x != y);
		} else if (starts(v, "ptr_munge=")) {
			const u64 p = hex(v + 10, &e);
			line("apple ptr_munge ", !*e && p != 0);
		} else if (starts(v, "main_stack=")) {
			u64 f[4] = {0}; int n = 0;
			for (e = v + 11; n < 4; e++) { f[n++] = hex(e, &e); if (*e != ',') break; }
			line("apple main_stack ", n == 4 && !*e && f[0] == STACK_TOP && f[1] == STACK_SIZE &&
			     f[2] == STACK_TOP - STACK_SIZE && f[3] == STACK_SIZE && (u64)sp < f[0] && (u64)sp > f[2]);
		} else {
			say("apple ? "); say(v); say("\n");
		}
		*(volatile char *)*a = v[0]; /* the libraries wipe what they read: writable */
	}
	line("strings_in_stack ", in_stack);
	/* the whole main stack is there: touch it down to its last page */
	for (u64 at = (u64)&dyld_vars - 0x1000; at >= STACK_TOP - STACK_SIZE; at -= 0x1000)
		*(volatile char *)at = 1;
	say("stack whole\n");

	/* enter the program */
	const u32 ncmds = h[4];
	const unsigned char *p = mh + 32;
	u64 text = 0, thread_pc = 0, main_off = 0;
	int have_main = 0;
	for (u32 i = 0; i < ncmds; i++, p += ((const u32 *)p)[1]) {
		const struct seg *s = (const struct seg *)p;
		if (s->cmd == 0x19 && s->fileoff == 0 && s->filesize) text = s->vmaddr;
		if (s->cmd == 0x5) thread_pc = *(const u64 *)(p + 16 + 16 * 8);
		if (s->cmd == 0x80000028u) { main_off = *(const u64 *)(p + 8); have_main = 1; }
	}
	line("program_slid ", (u64)mh != text);
	if (have_main) {
		say("entry LC_MAIN\n");
		int (*f)(u64, char **, char **, char **) = (int (*)(u64, char **, char **, char **))(mh + main_off);
		sys3(1, (u64)f(argc, argv, envp, apple), 0, 0);
	}
	say("entry LC_UNIXTHREAD\n");
	const u64 pc = thread_pc + ((u64)mh - text);
	__asm__ volatile("movq %0,%%rsp\n jmpq *%1" : : "r"(sp + 1), "r"(pc));
	__builtin_unreachable();
}
