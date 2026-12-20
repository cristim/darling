// Exercises the real socket_bitmap_get/put (extracted from mldr.c) with thread-like
// create/destroy churn and checks them against a reference model.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <pthread.h>
#include <sys/resource.h>
#include "extracted.inc"

#define MAX_FDS 4096
// indexed by bitmap index (socket_bitmap.highest - fd)
static bool in_use[MAX_FDS];

static void check(const char* what) {
	int highest_used = -1;
	for (int idx = 0; idx < MAX_FDS; ++idx) {
		if (in_use[idx]) {
			highest_used = idx;
		}
	}
	if (highest_used >= 0 && ((size_t)highest_used >= socket_bitmap.bit_length || !socket_bitmap.bits)) {
		printf("FAIL after %s: in-use index %d is outside the bookkeeping (bit_length=%zu, bits=%p)\n",
			what, highest_used, socket_bitmap.bit_length, (void*)socket_bitmap.bits);
		exit(1);
	}
	if (socket_bitmap.bit_length > 0 && !socket_bitmap.bits) {
		printf("FAIL after %s: bit_length=%zu but bits is NULL\n", what, socket_bitmap.bit_length);
		exit(1);
	}
}

static int get(void) {
	int fd = socket_bitmap_get(&socket_bitmap);
	int idx = socket_bitmap.highest - fd;
	if (fd < 0 || idx < 0 || idx >= MAX_FDS || in_use[idx]) {
		printf("FAIL: get returned %d (already in use or invalid)\n", fd);
		exit(1);
	}
	in_use[idx] = true;
	check("get");
	return fd;
}

static void put(int fd) {
	in_use[socket_bitmap.highest - fd] = false;
	socket_bitmap_put(&socket_bitmap, fd);
	check("put");
}

int main(void) {
	int fds[MAX_FDS];

	// Deterministic sequence: 24 live descriptors, close the top byte (indices 16..23)
	// from the lowest index up, so index 23 is released last while indices 0..15 stay live.
	for (int i = 0; i < 24; ++i) fds[i] = get();
	for (int i = 16; i < 24; ++i) put(fds[i]);
	// the freed descriptors must be handed out again without touching live ones
	for (int i = 16; i < 24; ++i) fds[i] = get();
	for (int i = 0; i < 24; ++i) put(fds[i]);
	if (socket_bitmap.bit_length != 0) {
		printf("FAIL: bitmap not empty after releasing everything (bit_length=%zu)\n", socket_bitmap.bit_length);
		return 1;
	}

	// Randomised grow/shrink churn.
	srand(12345);
	int live[MAX_FDS], n = 0;
	for (int step = 0; step < 200000; ++step) {
		int grow = n == 0 || (n < 300 && rand() % 100 < (step % 2000 < 1000 ? 70 : 30));
		if (grow) {
			live[n++] = get();
		} else {
			int k = rand() % n;
			put(live[k]);
			live[k] = live[--n];
		}
	}
	while (n) put(live[--n]);

	// Descriptors the bitmap never handed out must be ignored, also when the bitmap is empty.
	int tracked = get();
	socket_bitmap_put(&socket_bitmap, 3);
	socket_bitmap_put(&socket_bitmap, socket_bitmap.highest + 1);
	socket_bitmap_put(&socket_bitmap, -1);
	check("untracked put");
	put(tracked);
	socket_bitmap_put(&socket_bitmap, 3);
	check("untracked put on empty bitmap");
	printf("PASS\n");
	return 0;
}
