// f: are the logs 0 to 79 different from each other? f N: is there a log N?
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/Home.framework/Home", RTLD_NOW); id (*f)(NSUInteger) = h ? dlsym(h, "HFLogForCategory") : NULL; if (!f) return 1;
	if (c > 1) { id x = f(atoi(v[1])); if (!x) { printf("%s none\n", v[1]); return 0; } printf("%s log %d\n", v[1], [x isKindOfClass:NSClassFromString(@"OS_os_log")]); return 0; }
	id o[80]; int none = 0, same = 0, again = 0; for (int i = 0; i < 80; i++) { o[i] = f(i); none += !o[i]; } for (int i = 0; i < 80; i++) { again += f(i) == o[i]; for (int j = 0; j < i; j++) if (o[i] == o[j]) { printf("%d is the log of %d\n", i, j); same++; break; } }
	printf("0 to 79: none %d, same as an earlier one %d, same again %d\n", none, same, again); return 0; } }
