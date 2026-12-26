// values PATH NAME...: the value of a layout constant, read only when its address lies inside the constants section of its library.
// Prints the name, inside or outside, and the value. Nothing else of the library is read or printed.
#import <CoreGraphics/CoreGraphics.h>
#import <dlfcn.h>
#import <mach-o/getsect.h>
#import <stdio.h>
#import <string.h>

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IOLBF, 0);
	void *handle = dlopen(argv[1], RTLD_NOW);
	if (!handle) { puts("not loaded"); return 1; }
	for (int i = 2; i < argc; i++) {
		int isSize = strstr(argv[i], "ViewSize") != NULL;
		size_t need = isSize ? sizeof(CGSize) : sizeof(CGFloat);
		const uint8_t *symbol = dlsym(handle, argv[i]);
		Dl_info info;
		if (!symbol) { printf("%s not exported\n", argv[i]); continue; }
		unsigned long size = 0;
		const uint8_t *start = dladdr(symbol, &info) ? getsectiondata((const struct mach_header_64 *)info.dli_fbase, "__TEXT", "__const", &size) : NULL;
		if (!start || symbol < start || symbol + need > start + size) { printf("%s exported, outside\n", argv[i]); continue; }
		if (isSize) { CGSize v; memcpy(&v, symbol, sizeof v); printf("%s exported, inside, %.17g x %.17g\n", argv[i], v.width, v.height); }
		else { CGFloat v; memcpy(&v, symbol, sizeof v); printf("%s exported, inside, %.17g\n", argv[i], v); }
	}
	return 0;
}
