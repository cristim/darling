#!/bin/bash
# Prints only what our own programs and textutil print.
sw_vers -productVersion; uname -m
clang -w -framework Foundation probes/bom.m -o bom 2>/dev/null && ./bom; echo "bom rc $?"
cat > e.m <<'X'
#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool {
  NSStringEncoding e[] = {NSUTF16StringEncoding, NSUTF32StringEncoding, NSUTF8StringEncoding};
  for (int i = 0; i < 3; i++) printf("empty %d: %lu\n", i, (unsigned long)[[@"" dataUsingEncoding:e[i]] length]);
} return 0; }
X
clang -w -framework Foundation e.m -o e 2>/dev/null && ./e
mkdir w; cd w
printf '%s' '{\rtf1\ansi A\~B\_C\u8364 \~D\u8364\_E\u8364 ?F}' > c.rtf; textutil -convert txt c.rtf 2>&1; xxd c.txt
printf 'hello\n' > a.txt; textutil -convert rtfd a.txt; ln -s a.rtfd link.rtfd; textutil -convert txt -output l.txt link.rtfd; echo "link rc $?"; cat l.txt; echo
textutil -convert txt -help a.txt > h 2>&1; echo "convert+help rc $?"; head -3 h
textutil -help > h 2>&1; echo "help rc $?"; head -1 h; textutil -help -bogus > h 2>&1; echo "help+bogus rc $?"; head -1 h
textutil -convert txt -encoding UTF-16 -output u.txt a.txt; xxd u.txt
