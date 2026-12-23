// Prints the value of documented, exported constants: "framework name type" lines on standard input. Type s is a string, anything else a number.
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>

static sigjmp_buf again;
static void fault(int number) { siglongjmp(again, number); }

static void show(const char *framework, const char *name, const char *type, void *slot)
{
	char text[2048];
	if (!strcmp(type, "s")) {
		CFTypeRef value = *(CFTypeRef *)slot;
		if (value == NULL) printf("%s\t%s\tNULL\n", framework, name);
		else if (CFGetTypeID(value) != CFStringGetTypeID()) printf("%s\t%s\tnot a string\n", framework, name);
		else if (CFStringGetCString(value, text, sizeof(text), kCFStringEncodingUTF8)) printf("%s\t%s\t\"%s\"\n", framework, name, text);
		else printf("%s\t%s\tnot printable\n", framework, name);
	} else if (!strcmp(type, "float")) printf("%s\t%s\t%.9g\n", framework, name, *(float *)slot);
	else if (!strcmp(type, "int")) printf("%s\t%s\t%d\n", framework, name, *(int *)slot);
	else if (!strcmp(type, "uint32_t")) printf("%s\t%s\t%u\n", framework, name, *(unsigned *)slot);
	else if (!strcmp(type, "NSInteger") || !strcmp(type, "NSUInteger")) printf("%s\t%s\t%ld\n", framework, name, *(long *)slot);
	else printf("%s\t%s\t%.17g\n", framework, name, *(double *)slot);
}

int main(void)
{
	static char framework[64], name[160], type[40], path[256];
	setvbuf(stdout, NULL, _IOLBF, 0);
	signal(SIGSEGV, fault);
	signal(SIGBUS, fault);
	while (scanf("%63s %159s %39s", framework, name, type) == 3) {
		snprintf(path, sizeof(path), "/System/Library/Frameworks/%s.framework/%s", framework, framework);
		void *handle = dlopen(path, RTLD_LAZY);
		void *slot = handle ? dlsym(handle, name) : NULL;
		if (slot == NULL) slot = dlsym(RTLD_DEFAULT, name);
		if (slot == NULL) printf("%s\t%s\tnot exported\n", framework, name);
		else if (sigsetjmp(again, 1)) printf("%s\t%s\tnot readable\n", framework, name);
		else show(framework, name, type, slot);
	}
	return 0;
}
