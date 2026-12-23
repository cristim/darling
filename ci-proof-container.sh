#!/bin/bash
# what Mageia's libtiff header and Alpine's clang do
set -u
docker run --rm -i mageia:9 bash -s <<'I'
dnf -y -q install clang multiarch-utils 'pkgconfig(libtiff-4)' 'pkgconfig(libpng)' 'pkgconfig(libjpeg)' 'pkgconfig(freetype2)' giflib-devel >/tmp/i 2>&1 || urpmi --auto --no-suggests clang multiarch-utils libtiff-devel libpng-devel libjpeg-devel libfreetype6-devel giflib-devel >/tmp/i 2>&1 || tail -5 /tmp/i
echo "headers that dispatch:"; grep -rl multiarch-dispatch /usr/include 2>/dev/null | head -20
cat /usr/include/tiffconf.h | head -20; sed -n 1,90p /usr/include/multiarch-dispatch.h
printf '#include <tiffconf.h>\nint x;\n' > /tmp/a.c; printf '#define __linux__\n#include <tiffconf.h>\n#undef __linux__\nint x;\n' > /tmp/b.c
for a in i386 x86_64 arm64; do for f in a b; do echo "== $a $f"; clang -target $a-apple-darwin20 -E /tmp/$f.c 2>&1 >/dev/null | grep -E 'error' | sort | uniq -c | head -4; echo "exit ${PIPESTATUS[0]}"; done; done
I
docker run --rm -i alpine:edge sh -s <<'I'
apk add -q clang binutils abuild >/dev/null 2>&1; clang --version | head -1; echo 'int main(void){return 0;}' > /a.c
echo "darwin link line has --as-needed: $(clang -target x86_64-apple-darwin20 -shared -### /a.c 2>&1 | grep -c -- as-needed)"; echo "linux link line has --as-needed: $(clang -### /a.c 2>&1 | grep -c -- as-needed)"
grep -rn LDFLAGS /etc/abuild.conf /usr/share/abuild 2>/dev/null | head
I
