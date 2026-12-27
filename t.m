#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); dlopen("/System/Library/Frameworks/Photos.framework/Photos", RTLD_NOW);
	int w = atoi(argv[1]); BOOL (*f)(uint64_t) = dlsym(RTLD_DEFAULT, "PHPhotosHighlightTypeConsideredTrip"); BOOL (*g)(void) = dlsym(RTLD_DEFAULT, "PHSensitiveContentAnalysisAvailable");
	if (w == 0) { printf("A4 trip"); for (int i = -2; i < 40; i++) if (f(i)) printf(" %d", i); printf("\n"); }
	if (w == 1) printf("A4 available %d\n", g());
	return 0; }
