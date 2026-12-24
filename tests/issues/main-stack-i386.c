// CFLAGS: -arch i386
// Copyright (C) 2026 Darling Team
//
// The stack that pthread reports for the main thread is all of it: it ends at a page boundary, above main's frame and
// its argument vector. Garbage collectors take their bounds from it: Mono rounds the start down to a page and
// aborts ("Can only lower stack end") when that leaves main's frame outside. Same results on macOS.
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define CHECK(what, ok) do { int good = (ok); printf("%s %s\n", good ? "ok  " : "FAIL", what); failures += !good; } while (0)

int main(int argc, char **argv) {
	int local = 0;
	uintptr_t top = (uintptr_t)pthread_get_stackaddr_np(pthread_self()), size = pthread_get_stacksize_np(pthread_self());
	uintptr_t page = (uintptr_t)getpagesize(), bottom = top - size;
	(void)argc;
	printf("%zu-bit, main's frame %#lx below the end\n", 8 * sizeof(void *), (unsigned long)(top - (uintptr_t)&local));
	CHECK("the stack ends at a page boundary", top % page == 0);
	CHECK("main's frame is in the stack", (uintptr_t)&local < top && (uintptr_t)&local > bottom);
	CHECK("main's frame is in the stack as Mono computes it", (uintptr_t)&local < (bottom & ~(page - 1)) + size);
	CHECK("the argument vector is in the stack", (uintptr_t)argv < top && (uintptr_t)argv > bottom);
	printf("%d failed\n", failures);
	return failures != 0;
}
