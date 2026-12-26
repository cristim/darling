// call NAME KIND [ARGUMENT...]: calls one function that apps import, by name, and prints its result. The argument types are guesses
// from the names, so each call runs in a process of its own. KIND: object, bool. An argument is a string, or "nil".
#import <Foundation/Foundation.h>
#import <dlfcn.h>

int main(int argc, char **argv)
{
	@autoreleasepool {
		void *handle = dlopen("/System/Library/PrivateFrameworks/TelephonyUtilities.framework/TelephonyUtilities", RTLD_NOW);
		void *(*function)(void *, void *, void *) = (void *(*)(void *, void *, void *))dlsym(handle, argv[1]);
		if (!function) { puts("missing"); return 2; }
		void *arguments[3] = { NULL, NULL, NULL };
		for (int i = 3; i < argc && i < 6; i++)
			if (strcmp(argv[i], "nil")) arguments[i - 3] = (__bridge_retained void *)@(argv[i]);
		void *result = function(arguments[0], arguments[1], arguments[2]);
		if (!strcmp(argv[2], "bool")) { printf("bool %d\n", (int)(unsigned char)(uintptr_t)result); return 0; }
		if (!result) { puts("nil"); return 0; }
		printf("raw %p\n", result); fflush(stdout);
		id object = (__bridge id)result;
		printf("%s: %s\n", object_getClassName(object), [[object description] UTF8String]);
	}
	return 0;
}
