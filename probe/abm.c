// abm.c NAME FIRST: calls a function that asks for a device path, with six writable buffers, the first holding FIRST.
// Prints the result as a number, and which buffers changed with the length of what they hold. No text.
#include <dlfcn.h>
#include <mach/mach.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
static char b[6][8192], o[6][8192];
static int readable(uintptr_t p) { char c; vm_size_t n = 0; return p && !vm_read_overwrite(mach_task_self(), p, 1, (vm_address_t)&c, &n); }
int main(int c, char **v) {
	void *l = dlopen("/System/Library/PrivateFrameworks/apfs_boot_mount.framework/apfs_boot_mount", RTLD_NOW);
	uintptr_t (*f)(void *, void *, void *, void *, void *, void *) = dlsym(l, v[1]); if (!f) return puts("missing"), 1;
	strcpy(b[0], v[2]); if (c > 3) *(uint64_t *)b[2] = 1024; memcpy(o, b, sizeof b);
	uintptr_t r = c > 3 ? f(b[0], b[1], (void *)1024, b[3], b[4], b[5]) : f(b[0], b[1], b[2], b[3], b[4], b[5]);
	printf("%s first length %zu size %d: int %d pointer %d", v[1], strlen(v[2]), c > 3, (int)r, r > 65536 && readable(r));
	for (int i = 0; i < 6; i++) if (memcmp(b[i], o[i], 8192)) { int n = 0; for (int k = 0; k < 8192; k++) n += b[i][k] != o[i][k]; printf(", buffer %d changed %d bytes, text length %zu, starts with /dev/ %d, with disk %d", i, n, strnlen(b[i], 8192), !strncmp(b[i], "/dev/", 5), !strncmp(b[i], "disk", 4)); }
	puts(""); return 0; }
