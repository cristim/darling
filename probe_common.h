#ifndef B56_PROBE_COMMON_H
#define B56_PROBE_COMMON_H

#import <CoreFoundation/CoreFoundation.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <pthread.h>
#include <setjmp.h>
#include <signal.h>
#include <stdatomic.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static sigjmp_buf g_jmp;
static pthread_t g_probe_thread;
static volatile sig_atomic_t g_in_probe = 0;

static const int k_caught_sigs[] = { SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT };
#define NUM_CAUGHT_SIGS (sizeof(k_caught_sigs) / sizeof(k_caught_sigs[0]))

static void fault_handler(int sig)
{
	if (g_in_probe && pthread_equal(pthread_self(), g_probe_thread)) {
		g_in_probe = 0;
		siglongjmp(g_jmp, sig);
	}
	struct sigaction dfl = { 0 };
	dfl.sa_handler = SIG_DFL;
	sigemptyset(&dfl.sa_mask);
	sigaction(sig, &dfl, NULL);
	raise(sig);
}

static void install_fault_handlers(struct sigaction olds[NUM_CAUGHT_SIGS], int ok[NUM_CAUGHT_SIGS])
{
	struct sigaction sa = { 0 };
	sa.sa_handler = fault_handler;
	sigemptyset(&sa.sa_mask);
	sa.sa_flags = 0;
	for (size_t i = 0; i < NUM_CAUGHT_SIGS; i++) {
		memset(&olds[i], 0, sizeof(olds[i]));
		ok[i] = (sigaction(k_caught_sigs[i], &sa, &olds[i]) == 0);
	}
}

static void restore_fault_handlers(const struct sigaction olds[NUM_CAUGHT_SIGS], const int ok[NUM_CAUGHT_SIGS])
{
	atomic_signal_fence(memory_order_seq_cst);
	g_in_probe = 0;
	for (size_t i = 0; i < NUM_CAUGHT_SIGS; i++) {
		if (ok[i])
			sigaction(k_caught_sigs[i], &olds[i], NULL);
	}
}

static const char *sym_image(const void *sym)
{
	Dl_info info = { 0 };
	return (sym && dladdr(sym, &info) && info.dli_fname) ? info.dli_fname : "<unknown>";
}

static inline int conforms_along_chain(Class cls, Protocol *proto)
{
	Class cur = cls;
	int depth = 0;
	while (cur && depth < 32) {
		if (class_conformsToProtocol(cur, proto))
			return 1;
		cur = class_getSuperclass(cur);
		depth++;
	}
	return 0;
}

static inline void inspect_class(const char *name)
{
	Class cls = objc_getClass(name);
	if (!cls) {
		printf("CLASS %s=MISSING\n", name);
		return;
	}
	printf("CLASS %s=FOUND image=%s instanceSize=%zu NSSecureCoding=%d NSCopying=%d chain=",
		name, sym_image((__bridge const void *)cls), class_getInstanceSize(cls),
		conforms_along_chain(cls, @protocol(NSSecureCoding)),
		conforms_along_chain(cls, @protocol(NSCopying)));
	Class cur = cls;
	int depth = 0;
	while (cur && depth < 32) {
		if (depth > 0)
			printf("->");
		printf("%s", class_getName(cur));
		cur = class_getSuperclass(cur);
		depth++;
	}
	printf("\n");
}

static inline void probe_cfstring(void *h, const char *name)
{
	dlerror();
	void *sym = dlsym(h, name);
	if (!sym) {
		const char *err = dlerror();
		printf("CONST %s=MISSING (%s)\n", name, err ? err : "not found");
		return;
	}
	const char *img = sym_image(sym);
	if (((uintptr_t)sym % _Alignof(CFTypeRef)) != 0) {
		printf("CONST %s=FOUND image=%s UNALIGNED\n", name, img);
		return;
	}
	struct sigaction olds[NUM_CAUGHT_SIGS];
	int ok[NUM_CAUGHT_SIGS];
	install_fault_handlers(olds, ok);
	int sig = sigsetjmp(g_jmp, 1);
	if (sig != 0) {
		restore_fault_handlers(olds, ok);
		printf("CONST %s=FOUND image=%s FAULT(sig=%d)\n", name, img, sig);
		return;
	}
	g_in_probe = 1;
	atomic_signal_fence(memory_order_seq_cst);
	CFTypeRef val = *(CFTypeRef const volatile *)sym;
	if (!val) {
		restore_fault_handlers(olds, ok);
		printf("CONST %s=FOUND image=%s value=NULL\n", name, img);
		return;
	}
	if ((uintptr_t)val < 0x10000ULL) {
		restore_fault_handlers(olds, ok);
		printf("CONST %s=FOUND image=%s SMALL_INT=%llu\n", name, img, (unsigned long long)(uintptr_t)val);
		return;
	}
	CFTypeID tid = CFGetTypeID(val);
	if (tid != CFStringGetTypeID()) {
		restore_fault_handlers(olds, ok);
		printf("CONST %s=FOUND image=%s NON_CFSTRING(tid=%lu)\n", name, img, (unsigned long)tid);
		return;
	}
	CFStringRef sref = (CFStringRef)val;
	CFIndex len = CFStringGetLength(sref);
	char buf[512];
	const char *s = CFStringGetCString(sref, buf, sizeof(buf), kCFStringEncodingUTF8)
		? buf : "<non-utf8-or-too-long>";
	restore_fault_handlers(olds, ok);
	printf("CONST %s=FOUND image=%s len=%ld value=\"", name, img, (long)len);
	for (const unsigned char *p = (const unsigned char *)s; *p; p++) {
		if (*p == '"' || *p == '\\')
			printf("\\%c", *p);
		else if (*p == '\n')
			fputs("\\n", stdout);
		else if (*p == '\r')
			fputs("\\r", stdout);
		else if (*p < 0x20 || *p == 0x7f)
			printf("\\x%02x", *p);
		else
			putchar(*p);
	}
	fputs("\"\n", stdout);
}

static inline void probe_sym_presence(void *h, const char *name)
{
	dlerror();
	void *sym = dlsym(h, name);
	if (!sym) {
		const char *err = dlerror();
		printf("SYM %s=MISSING (%s)\n", name, err ? err : "not found");
		return;
	}
	printf("SYM %s=FOUND image=%s\n", name, sym_image(sym));
}

static inline void probe_int32(void *h, const char *name)
{
	dlerror();
	void *sym = dlsym(h, name);
	if (!sym) {
		const char *err = dlerror();
		printf("INT32 %s=MISSING (%s)\n", name, err ? err : "not found");
		return;
	}
	const char *img = sym_image(sym);
	if (((uintptr_t)sym % _Alignof(int32_t)) != 0) {
		printf("INT32 %s=FOUND image=%s UNALIGNED\n", name, img);
		return;
	}
	struct sigaction olds[NUM_CAUGHT_SIGS];
	int ok[NUM_CAUGHT_SIGS];
	install_fault_handlers(olds, ok);
	int sig = sigsetjmp(g_jmp, 1);
	if (sig != 0) {
		restore_fault_handlers(olds, ok);
		printf("INT32 %s=FOUND image=%s FAULT(sig=%d)\n", name, img, sig);
		return;
	}
	g_in_probe = 1;
	atomic_signal_fence(memory_order_seq_cst);
	int32_t v = *(const int32_t volatile *)sym;
	restore_fault_handlers(olds, ok);
	printf("INT32 %s=FOUND image=%s value=%d\n", name, img, (int)v);
}

#endif
