// Only linked into our own test: where a crash comes from. Names of functions only for our own files.
#include <dlfcn.h>
#include <execinfo.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
static void report(int s) { void *a[40]; int n = backtrace(a, 40); for (int i = 0; i < n; i++) { Dl_info d = { 0 }; dladdr(a[i], &d); const char *f = d.dli_fname ? d.dli_fname : "?", *t = strrchr(f, '/'); int own = strstr(f, "/own/") || strstr(f, "o_ios"); printf("TRACE %d signal %d %s %s\n", i, s, t ? t + 1 : f, own && d.dli_sname ? d.dli_sname : "-"); } fflush(stdout); _exit(134); }
__attribute__((constructor)) static void start(void) { setvbuf(stdout, NULL, _IONBF, 0); signal(SIGABRT, report); signal(SIGSEGV, report); signal(SIGTRAP, report); signal(SIGILL, report); }
#include <objc/runtime.h>
// Whose class a name finds
__attribute__((destructor)) static void owners(void) { static const char *const n[] = { "BLDownloadQueue", "DDRevealBridge", "FMDistanceBadge", "HLPHelpViewController", "HRETemplate", "NYAssembly", "STLockoutViewController" }; for (int i = 0; i < 7; i++) { Class c = objc_getClass(n[i]); const char *f = c ? class_getImageName(c) : NULL; printf("TRACE class %s from %s\n", n[i], !f ? "nowhere" : strstr(f, "/own/") ? "ours" : "Apple"); } fflush(stdout); }
