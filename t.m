#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); dlopen("/System/Library/Frameworks/EventKit.framework/EventKit", RTLD_NOW);
	const char *n = argv[1][0] == '0' ? "EKDatabaseTruthFileMigrationMigrationIsComplete" : "EKDatabasePerformMigrationIfNeeded"; long (*f)(void *, void *, void *) = dlsym(RTLD_DEFAULT, n);
	for (int i = 0; i < 2; i++) { long r = f(NULL, NULL, NULL); printf("EM %s call %d: low byte %d, whole %lx\n", n, i, (int)(r & 0xff), r); } return 0; }
