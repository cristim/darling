sw_vers -productVersion
h='#define GL_GLEXT_PROTOTYPES 1
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>'
for n in $(grep -oE '\b(GL_[A-Z0-9_]+|gl[A-Z][A-Za-z0-9]+|kCGL[A-Za-z]+|CGL[A-Z][A-Za-z]+)\b' v.c | sort -u); do
  case $n in CGLPixelFormat*|CGLContextObj) continue;; esac
  printf '%s\nint main(void) { (void)%s; return 0; }\n' "$h" "$n" > p.c
  clang -w -fsyntax-only p.c 2> /dev/null || echo "missing $n"
done
for f in '' '-std=gnu99'; do clang -w $f -framework OpenGL -o v v.c 2> /dev/null; echo "build '$f' $?"; done
clang -w -fsyntax-only v.c 2>&1 | grep -oE '^v\.c:[0-9]+:[0-9]+: error' | head
[ -x v ] && perl -e 'alarm 60; exec @ARGV' ./v; echo "exit $?"
