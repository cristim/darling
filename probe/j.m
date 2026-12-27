// The device functions of WeatherUI: each called twice without arguments in its own process.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdbool.h>
#include <unistd.h>
#include <sys/wait.h>
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/WeatherUI.framework/Versions/A/WeatherUI", RTLD_NOW); printf("opened %d\n", !!h); if (!h) return 1; char n[128]; FILE *f = fopen("WeatherUI.names", "r");
	while (fgets(n, sizeof(n), f)) { n[strcspn(n, "\n")] = 0; bool (*q)(void) = (bool (*)(void))dlsym(h, n); if (!q) { printf("missing %s\n", n); continue; }
		pid_t p = fork(); if (!p) { alarm(10); bool a = q(), b = q(); printf("value %s %d %d\n", n, a, b); _exit(0); } int s = 0; waitpid(p, &s, 0); if (s) printf("died %s status %d\n", n, s); }
	return 0; }
