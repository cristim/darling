#!/bin/bash
# What a file mmap with PROT_EXEC does on this machine, by our own programs only. usage: quirk-probe.sh OUT
set -u
mkdir -p "$1"; cd "$(dirname "$0")/../.." && src=$PWD; cd "$1" || exit 2
sw_vers; csrutil status; sysctl kern.hv_vmm_present kern.osversion kern.osproductversion hw.pagesize hw.model; DevToolsSecurity -status
spctl --status
cat > p.c <<'C'
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
int main(int c, char **v) {
	for (int i = 1; i < c; i++) {
		int fd = open(v[i], O_RDONLY);
		errno = 0; void *d = mmap(0, 0x4000, PROT_READ | PROT_EXEC, MAP_PRIVATE, fd, 0);
		const char *a = d == MAP_FAILED ? strerror(errno) : "maps";
		errno = 0; void *r = mmap(0, 0x4000, PROT_READ, MAP_PRIVATE, fd, 0);
		int m = mprotect(r, 0x4000, PROT_READ | PROT_EXEC);
		printf("  %-14s direct rx: %-26s r, then mprotect rx: %s\n", strrchr(v[i], '/') ? strrchr(v[i], '/') + 1 : v[i], a, m ? strerror(errno) : "works");
	}
}
C
clang p.c -o plain; cp plain hardened; codesign -s - -f -o runtime hardened 2> /dev/null
clang "$src/tests/mldr-macos/quirk_exec_mmap.c" -o quirk
clang -arch arm64 -O1 -fno-stack-protector -ffreestanding -nostdlib -static -DIMG_A -Wl,-e,_a_entry -Wl,-image_base,0x10000000000 \
	-Wl,-pagezero_size,0x4000 "$src/tests/mldr-macos/images.c" -I"$src/src/startup/mldr-macos" -o img_linker # as ld signs it
cp img_linker img_adhoc; codesign -s - -f img_adhoc 2> /dev/null
cp img_linker img_unsigned; codesign --remove-signature img_unsigned
head -c 40000 /dev/urandom > junk; clang -dynamiclib -x c /dev/null -o lib.dylib
for p in plain hardened; do echo "$p program:"; ./$p img_linker img_adhoc img_unsigned plain lib.dylib junk; done
echo "the row itself, three times:"; for i in 1 2 3; do ./quirk img_adhoc; done
