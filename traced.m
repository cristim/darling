// t.m CASE: the four functions of TeaFoundation that News and Weather import. Prints numbers and kinds, no text and no addresses.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <sys/ptrace.h>
#include <sys/wait.h>
#include <unistd.h>
static void *m; static void *S(const char *n) { return dlsym(m, n); }
static int handlers(void) { int n = 0; for (int s = 1; s < 32; s++) { struct sigaction a; if (!sigaction(s, NULL, &a) && a.sa_handler != SIG_DFL && a.sa_handler != SIG_IGN) n++; } return n; }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); m = dlopen("own/System/Library/PrivateFrameworks/TeaFoundation.framework/TeaFoundation", RTLD_NOW); if (!m) { puts("not opened"); return 1; }
	if (k == 0) printf("being debugged: %d\n", ((unsigned char (*)(void))S("TFAmIBeingDebugged"))());
	if (k == 1) { pid_t p = fork(); if (!p) { ptrace(PT_TRACE_ME, 0, 0, 0); printf("being debugged when traced: %d\n", ((unsigned char (*)(void))S("TFAmIBeingDebugged"))()); _exit(0); } waitpid(p, NULL, 0); }
	if (k == 2 || k == 3) { long r = ((long (*)(id))S("TFCallbackScopeAny"))(k == 2 ? nil : @"a"); printf("scope %d: %s", k, r > -100000 && r < 100000 ? "a small number " : "something else"); if (r > -100000 && r < 100000) printf("%ld, as int %d, as byte %d", r, (int)r, (unsigned char)r); puts(""); }
	if (k == 4) { long r = ((long (*)(void))S("TFCallbackScopeAny"))(); if (r > 100000 || r < -100000) { id o = (id)r; printf("scope is an object: string %d number %d block %d, same again %d\n", [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSNumber class]], [o isKindOfClass:NSClassFromString(@"NSBlock")], r == ((long (*)(void))S("TFCallbackScopeAny"))()); if ([o isKindOfClass:[NSString class]]) printf("  length %lu\n", (unsigned long)[o length]); } }
	if (k == 5) { long r = ((long (*)(void))S("TFCompletedStartup"))(); printf("completed startup returned, low byte %d\n", (unsigned char)r); }
	if (k == 6) { int a = handlers(); ((void (*)(id))S("TFSetupCrashDetector"))(nil); printf("crash detector with nil returned, signal handlers before %d after %d, exception handler %d\n", a, handlers(), NSGetUncaughtExceptionHandler() != NULL); }
	if (k == 7) { __block int n = 0; ((void (*)(id))S("TFSetupCrashDetector"))(^{ n++; }); printf("crash detector with a block returned, block called %d times\n", n); ((void (*)(void))S("TFCompletedStartup"))(); printf("  after completed startup: %d times\n", n); }
	if (k == 8) { int a = handlers(); ((void (*)(void))S("TFSetupCrashDetector"))(); ((void (*)(void))S("TFCompletedStartup"))(); printf("both without arguments returned, handlers before %d after %d\n", a, handlers()); }
	return 0; } }
