# Which imports define the short names of AssertMacros.h
for h in Foundation/Foundation.h AppKit/AppKit.h CoreServices/CoreServices.h CoreFoundation/CoreFoundation.h Carbon/Carbon.h AE/AE.h AssertMacros.h Security/Security.h IOKit/IOKitLib.h; do for x in "-x objective-c" "-x objective-c -fmodules" "-x c"; do
  case "$x$h" in "-x c"[FA]*Kit*|"-x cFoundation"*) continue;; esac
  printf '#include <%s>\n#ifdef check\n#define A 1\n#else\n#define A 0\n#endif\n#ifdef verify\n#define B 1\n#else\n#define B 0\n#endif\n#ifdef require\n#define C 1\n#else\n#define C 0\n#endif\n#ifdef __Check\n#define D 1\n#else\n#define D 0\n#endif\n#include <stdio.h>\nint main(void){printf("check %%d verify %%d require %%d __Check %%d\\n",A,B,C,D);return 0;}\n' $h > q.c
  clang $x -w q.c -o q 2>/dev/null && echo "$h [$x]: $(./q)" || echo "$h [$x]: does not compile"
done; done
