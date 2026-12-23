// CFLAGS: -O1
// Threads allocate, fill, grow and free blocks, and hand every other one to the next thread to free.
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { THREADS = 8, ROUNDS = 20000 };
static void* _Atomic slot[THREADS];
static _Atomic int bad;

static void* work(void* arg)
{
	const int me = (int) (intptr_t) arg;
	for (int i = 0; i < ROUNDS; i++) {
		size_t size = 1 + (size_t) (i * 7919 + me) % (i % 500 ? 900 : 200000);
		unsigned char* p = malloc(size);
		if (!p) { bad = 1; break; }
		memset(p, me + 1, size);
		unsigned char* q = realloc(p, size * 2);
		if (!q) { bad = 1; free(p); break; }
		if (q[0] != me + 1 || q[size - 1] != me + 1) bad = 1;
		if (i % 2)
			free(q);
		else
			free(atomic_exchange(&slot[(me + 1) % THREADS], (void*) q));
	}
	return NULL;
}

int main(void)
{
	pthread_t t[THREADS];
	for (int i = 0; i < THREADS; i++)
		if (pthread_create(&t[i], NULL, work, (void*) (intptr_t) i)) { printf("FAIL: pthread_create\n"); return 1; }
	for (int i = 0; i < THREADS; i++)
		pthread_join(t[i], NULL);
	for (int i = 0; i < THREADS; i++)
		free(slot[i]);
	printf(bad ? "FAIL: a block was lost or changed\n" : "PASS\n");
	return bad;
}
