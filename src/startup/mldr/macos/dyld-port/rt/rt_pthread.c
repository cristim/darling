/* SPDX-License-Identifier: APSL-2.0 */
/* What _pthread_set_self of libpthread calls, for an emulated x86_64 or i386 guest: XNU numbers, served by the engine. */
#include <sys/syscall.h>
#include "rt.h"

#if defined(__x86_64__)
static long call1(long nr, long a)
{
	long r;
	__asm__ volatile("syscall" : "=a"(r), "+D"(a) : "a"(nr) : "rcx", "r11", "rdx", "r8", "r9", "r10", "cc", "memory");
	return r;
}
/* class 2 (unix) thread_selfid, xnu bsd/kern/syscalls.master */
uint64_t __thread_selfid(void)
{
	long r = sys_call6(SYS_thread_selfid, 0, 0, 0, 0, 0, 0);
	return r < 0 ? (uint64_t)-1 : (uint64_t)r;
}
/* class 3 (machine) thread_fast_set_cthread_self64, xnu osfmk/i386/machdep_call.c: the base of gs */
void _thread_set_tsd_base(void *base) { call1(0x3000003, (long)base); }
#elif defined(__i386__)
/* BSD thread_selfid returns a 64-bit value in edx:eax */
uint64_t __thread_selfid(void) { return sys_call0_64(SYS_thread_selfid); }
/* machdep call 3 (thread_fast_set_cthread_self) via int $0x82, matching libsyscall/custom/custom.S */
void _thread_set_tsd_base(void *base)
{
	long nr = 3;
	__asm__ volatile(
		"pushl %[base]\n\t"
		"pushl $0\n\t"
		"int $0x82\n\t"
		"addl $8, %%esp"
		: "+a"(nr) : [base] "r"(base) : "ecx", "edx", "memory", "cc");
}
#endif
