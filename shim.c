// Calls a Swift getter with the return registers poisoned and a buffer as its indirect result.
#if defined(__arm64__)
__asm__(
".globl _callgetter\n.p2align 2\n_callgetter:\n"
"stp x29, x30, [sp, #-32]!\nmov x29, sp\nstr x19, [sp, #16]\n"
"mov x19, x2\nmov x9, x0\nmov x8, x1\n"
"mov x0, #0x5a5a\nmov x1, #0x5a5a\nmov x2, #0x5a5a\nmov x3, #0x5a5a\n"
"blr x9\n"
"stp x0, x1, [x19]\nstp x2, x3, [x19, #16]\n"
"ldr x19, [sp, #16]\nldp x29, x30, [sp], #32\nret\n");
#else
__asm__(
".globl _callgetter\n.p2align 4\n_callgetter:\n"
"pushq %rbp\nmovq %rsp, %rbp\npushq %rbx\npushq %r14\n"
"movq %rdx, %rbx\nmovq %rdi, %r11\nmovq %rsi, %rdi\nmovq %rsi, %rax\n"
"movq $0x5a5a, %rdx\nmovq $0x5a5a, %rcx\nmovq $0x5a5a, %r8\n"
"callq *%r11\n"
"movq %rax, 0(%rbx)\nmovq %rdx, 8(%rbx)\nmovq %rcx, 16(%rbx)\nmovq %r8, 24(%rbx)\n"
"popq %r14\npopq %rbx\npopq %rbp\nretq\n");
#endif
