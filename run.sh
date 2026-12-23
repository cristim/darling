#!/bin/bash
# vmmap from the outside, on a small program of ours; textutil with an unknown option
sw_vers -productVersion; uname -m
cat > v.c <<'C'
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/mman.h>
#include <fcntl.h>
int main(void) { void *a = mmap(0, 65536, 3, MAP_ANON|MAP_PRIVATE, -1, 0); *(int*)a = 1; int f = open("v.c", O_RDONLY); void *b = mmap(0, 100, 1, MAP_PRIVATE, f, 0); void *c = mmap(0, 32768, 0, MAP_ANON|MAP_PRIVATE, -1, 0); void *d = mmap(0, 32768, 3, MAP_ANON|MAP_SHARED, -1, 0);
void *e = mmap(0, 16384, 5, MAP_ANON|MAP_PRIVATE, -1, 0); printf("anon %p file %p none %p shared %p rx %p malloc %p main %p stack %p\n", a, b, c, d, e, malloc(99), main, &a); fflush(stdout); sleep(600); }
C
clang -w v.c -o v; ./v > addr & sleep 2; p=$!; cat addr
r() { echo "\$ vmmap $*"; "${S[@]}" vmmap "$@" > o 2> e; echo "exit $?"; head -${N:-12} o | cut -c1-200; [ -s e ] && { echo err:; head -5 e | cut -c1-200; }; }
S=(); N=4; r; r 999999; r -bogus $p; r nosuchname; S=(); N=400; r $p
S=(sudo); N=30; r $p; N=60; r -interleaved $p -wide; N=25; r -wide $p; r -summary $p; r -v $p; r v
N=400; r -interleaved $p | grep -E "$(tr ' ' '\n' < addr | grep 0x | sed 's/^0x//; s/....$//' | sort -u | paste -sd'|' -)"
echo "== textutil"; printf 'x\n' > a.txt; textutil -convert txt -bogus -stdout a.txt; echo "exit $?"; textutil -bogus -convert txt -stdout a.txt; echo "exit $?"; textutil -convert txt -title; echo "exit $?"
echo "== ours"; clang -w ours.c -o ours && sudo ./ours -interleaved $p -wide | head -60 | cut -c1-200; sudo vmmap -interleaved $p -wide > a; sudo ./ours -interleaved $p -wide > b
echo "== regions of the program, Apple then ours"; for f in a b; do grep -E "$(tr ' ' '\n' < addr | grep 0x | sed 's/^0x//; s/....$//' | sort -u | paste -sd'|' -)" $f | cut -c1-200; echo --; done
echo "== test"; clang -w test.c -o t1 && sudo ./t1; echo "RESULT test with Apple's vmmap: exit $?"
sed 's#/usr/bin/vmmap#./ours#g' test.c > t2.c; clang -w t2.c -o t2 && sudo ./t2; echo "RESULT test with ours: exit $?"
kill $p; exit 0
