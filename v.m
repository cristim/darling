#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); int w = atoi(argv[1]); @autoreleasepool { CGSize (*f)(id) = dlsym(RTLD_DEFAULT, "_UISheetFormSize"); CGSize z[] = { { 900, 700 }, { 1440, 900 }, { 2000, 1500 }, { 500, 400 }, { 390, 844 }, { 700, 1000 } };
	for (int i = 0; i < 6; i++) { UIWindow *win = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, z[i].width, z[i].height)]; UIView *v = [[UIView alloc] initWithFrame:win.bounds]; [win addSubview:v]; id o = w ? v : win; CGSize s = f(o); printf("B4 %s %g x %g size %g %g\n", w ? "view" : "window", z[i].width, z[i].height, s.width, s.height); }
	} return 0; }
