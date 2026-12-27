#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sysdir.h>
int main(int argc, char **argv) { @autoreleasepool { void *u = dlopen("/System/Library/PrivateFrameworks/UniversalAccess.framework/UniversalAccess", RTLD_NOW); BOOL (*e)(void) = dlsym(u, "UASystemSpringingEnabled"); double (*d)(void) = dlsym(u, "UASystemGetSpringingDelay"); printf("SH %s: enabled %d delay %.9g\n", argv[1], e(), d());
	if (argc > 2) { sysdir_search_path_enumeration_state (*p)(sysdir_search_path_directory_t, sysdir_search_path_domain_mask_t) = dlsym(RTLD_DEFAULT, "sysdir_start_search_path_enumeration_private"); for (int dir = 102; dir < 112; dir++) for (int m = 1; m < 32; m = m * 2 + 1) { printf("SH dir %d mask %x:", dir, m); char a[1024]; sysdir_search_path_enumeration_state s = p(dir, m); while ((s = sysdir_get_next_search_path_enumeration(s, a))) printf(" [%s]", a); puts(""); } } } return 0; }
