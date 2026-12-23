// Prints the value of exported CFString constants by name: "framework name" lines on standard input.
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdio.h>
int main(void)
{
	char framework[64], name[128], path[256], text[1024];
	while (scanf("%63s %127s", framework, name) == 2) {
		snprintf(path, sizeof(path), "/System/Library/Frameworks/%s.framework/%s", framework, framework);
		void *handle = dlopen(path, RTLD_LAZY);
		CFTypeRef *slot = handle ? (CFTypeRef *)dlsym(handle, name) : NULL;
		if (!slot) printf("%s\t%s\tnot exported\n", framework, name);
		else if (!*slot) printf("%s\t%s\tNULL\n", framework, name);
		else if (CFGetTypeID(*slot) != CFStringGetTypeID()) printf("%s\t%s\tnot a string\n", framework, name);
		else if (CFStringGetCString(*slot, text, sizeof(text), kCFStringEncodingUTF8)) printf("%s\t%s\t\"%s\"\n", framework, name, text);
		fflush(stdout);
	}
	return 0;
}
