// SPDX-License-Identifier: GPL-3.0-only
// The program dyld_stub.c enters: exits with 40 + argc, so a wrong stack shows in the status. Built as LC_MAIN and, with
// -DUNIXTHREAD, entered at `start` with the kernel's stack. It names libSystem and imports nothing from it.
#ifdef UNIXTHREAD
__asm__(".globl start\n"
	"start:\n"
	"	movq (%rsp),%rdi\n	addq $40,%rdi\n	movl $0x2000001,%eax\n	syscall\n	ud2\n");
#else
int main(int argc, char **argv, char **envp, char **apple)
{
	(void)argv;
	(void)envp;
	return apple[0] && apple[0][0] == 'e' ? 40 + argc : 1;
}
#endif
