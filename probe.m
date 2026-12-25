// Prints, for UIKit classes that applications import, the superclass chain and what public API shows of a new instance.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#include "names.h"

static void chain(Class c)
{
	for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s))
		printf(" : %s", class_getName(s));
}

static void view(UIView *v)
{
	CGSize i = v.intrinsicContentSize, f = [v sizeThatFits:CGSizeMake(300, 300)];
	printf("  frame %s bounds %s intrinsic %s fits %s\n", NSStringFromCGRect(v.frame).UTF8String,
		NSStringFromCGRect(v.bounds).UTF8String, NSStringFromCGSize(i).UTF8String, NSStringFromCGSize(f).UTF8String);
	printf("  user %d opaque %d clips %d hidden %d alpha %g background %d mode %ld layer %s subviews %lu\n",
		v.userInteractionEnabled, v.opaque, v.clipsToBounds, v.hidden, v.alpha, v.backgroundColor != nil,
		(long)v.contentMode, class_getName([v.class layerClass]), (unsigned long)v.subviews.count);
}

static void instance(Class c)
{
	if ([c isSubclassOfClass:UIView.class]) {
		view([[c alloc] initWithFrame:CGRectMake(0, 0, 100, 50)]);
		return;
	}
	id o = [[c alloc] init];
	printf("  init %s", o ? class_getName([o class]) : "nil");
	if (o) {
		printf(" equal-to-new %d copying %d coding %d", [o isEqual:[[c alloc] init]],
			[c conformsToProtocol:@protocol(NSCopying)], [c conformsToProtocol:@protocol(NSSecureCoding)]);
		if ([c isSubclassOfClass:UIGestureRecognizer.class])
			printf(" state %ld cancels %d", (long)[o state], [o cancelsTouchesInView]);
	}
	printf("\n");
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	for (unsigned i = 0; i < sizeof(names) / sizeof(*names); i++) {
		Class c = objc_getClass(names[i]);
		printf("%s", names[i]);
		if (!c) {
			printf(" MISSING\n");
			continue;
		}
		chain(c);
		printf(" ; image %s\n", strrchr(class_getImageName(c) ?: "/?", '/') + 1);
	}
	printf("== instances\n");
	for (unsigned i = 0; i < sizeof(names) / sizeof(*names); i++) {
		if (!objc_getClass(names[i]))
			continue;
		printf("%s\n", names[i]);
		int st = 0;
		char *const args[] = {argv[0], (char *)names[i], NULL};
		pid_t p = fork();
		if (!p) {
			alarm(20);
			setenv("ONE", names[i], 1);
			execv(argv[0], args);
			_exit(127);
		}
		waitpid(p, &st, 0);
		if (st)
			printf("  ended: %s %d\n", WIFSIGNALED(st) ? "signal" : "exit", WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
	}
	return 0;
}

__attribute__((constructor)) static void one(void)
{
	const char *n = getenv("ONE");
	if (!n)
		return;
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		@try {
			instance(objc_getClass(n));
		} @catch (NSException *e) {
			printf("  exception %s\n", e.name.UTF8String);
		}
	}
	_exit(0);
}
