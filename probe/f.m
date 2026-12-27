// Which categories have a log, and are the logs different from each other?
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/Home.framework/Home", RTLD_NOW); id (*f)(NSUInteger) = h ? dlsym(h, "HFLogForCategory") : NULL; if (!f) return 1;
	id o[300]; for (int i = 0; i < 300; i++) o[i] = f(i);
	for (int i = 0; i < 300; i++) { if (i == 0 || !o[i] != !o[i - 1]) printf("from %d: %s\n", i, o[i] ? "log" : "none"); for (int j = 0; j < i; j++) if (o[i] && o[i] == o[j]) { printf("%d is the log of %d\n", i, j); break; } }
	int same = 0; for (int i = 0; i < 300; i++) same += f(i) == o[i]; printf("same again %d of 300\n", same); return 0; } }
