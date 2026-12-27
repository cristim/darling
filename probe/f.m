// One guess for each text: equal or not, never the text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
static const char *const g[][2] = {
#include "g.h"
};
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen("/System/Library/PrivateFrameworks/VideosUI.framework/VideosUI", RTLD_NOW); if (!h) return 1;
	for (size_t i = 0; i < sizeof(g) / sizeof(*g); i++) { NSString **p = dlsym(h, g[i][0]); printf("guess %s equal %d\n", g[i][0], p && [*p isEqualToString:@(g[i][1])]); } return 0; } }
