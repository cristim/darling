// CFLAGS: -O2
// Speed of malloc and libdispatch: prints the best of 5 rounds in ns per operation. Fails only on wrong results.
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { ROUNDS = 5, THREADS = 4, LIVE = 512 };

static long counter;
static int bad;

static uint64_t nanoseconds(void)
{
	static mach_timebase_info_data_t base;
	if (!base.denom)
		mach_timebase_info(&base);
	return mach_absolute_time() * base.numer / base.denom;
}

// the function returns the number of operations it did, or 0 when a result was wrong
static void measure(const char* name, long (*function)(void))
{
	double best = 0;

	for (int i = 0; i < ROUNDS; i++) {
		uint64_t start = nanoseconds();
		long count = function();
		double each = count ? (double)(nanoseconds() - start) / count : 0;

		if (!count) {
			printf("FAIL %s\n", name);
			bad = 1;
			return;
		}
		if (i == 0 || each < best)
			best = each;
	}
	printf("%-28s %10.1f ns\n", name, best);
	fflush(stdout);
}

// keeps LIVE blocks and replaces them in a fixed pseudo-random order
static long churn(size_t smallest, size_t range, long count)
{
	unsigned char* live[LIVE] = { 0 };
	uint32_t seed = 1;
	long wrong = 0;

	for (long i = 0; i < count; i++) {
		seed = seed * 1664525 + 1013904223;
		unsigned slot = (seed >> 8) % LIVE;
		unsigned char tag = (unsigned char)slot;

		wrong += live[slot] && live[slot][0] != tag;
		free(live[slot]);
		live[slot] = malloc(smallest + (seed >> 12) % range);
		if (!live[slot])
			return 0;
		live[slot][0] = tag;
	}
	for (int i = 0; i < LIVE; i++)
		free(live[i]);
	return wrong ? 0 : count;
}

static long tiny(void) { return churn(1, 256, 400000); }
static long small(void) { return churn(1024, 14000, 200000); }
static long large(void) { return churn(200000, 400000, 4000); }

static long zeroed(void)
{
	for (int i = 0; i < 100000; i++) {
		unsigned char* block = calloc(1, 512);
		if (!block || block[0] || block[511])
			return 0;
		memset(block, 1, 512);
		free(block);
	}
	return 100000;
}

static long grow(void)
{
	long count = 0;
	for (int i = 0; i < 200; i++) {
		char* block = NULL;
		for (size_t size = 16; size <= 1 << 18; size *= 2, count++) {
			block = realloc(block, size);
			if (!block || (size > 16 && block[size / 2 - 1] != 'x'))
				return 0;
			block[size - 1] = 'x';
		}
		free(block);
	}
	return count;
}

static void* tinyThread(void* result)
{
	*(long*)result = churn(1, 256, 200000);
	return NULL;
}

static long threads(void)
{
	pthread_t thread[THREADS];
	long done[THREADS] = { 0 }, total = 0;

	for (int i = 0; i < THREADS; i++) {
		if (pthread_create(&thread[i], NULL, tinyThread, &done[i]))
			return 0;
	}
	for (int i = 0; i < THREADS; i++) {
		pthread_join(thread[i], NULL);
		if (!done[i])
			return 0;
		total += done[i];
	}
	return total;
}

static void add(void* context) { __atomic_fetch_add((long*)context, 1, __ATOMIC_RELAXED); }
static void addIndex(void* context, size_t index) { __atomic_fetch_add((long*)context, (long)index, __ATOMIC_RELAXED); }

static long serialAsync(void)
{
	dispatch_queue_t queue = dispatch_queue_create("speed.serial", NULL);
	__atomic_store_n(&counter, 0, __ATOMIC_SEQ_CST);
	for (int i = 0; i < 100000; i++)
		dispatch_async_f(queue, &counter, add);
	dispatch_sync_f(queue, &counter, add);
	dispatch_release(queue);
	return __atomic_load_n(&counter, __ATOMIC_SEQ_CST) == 100001 ? 100001 : 0;
}

static long serialSync(void)
{
	dispatch_queue_t queue = dispatch_queue_create("speed.sync", NULL);
	__atomic_store_n(&counter, 0, __ATOMIC_SEQ_CST);
	for (int i = 0; i < 300000; i++)
		dispatch_sync_f(queue, &counter, add);
	dispatch_release(queue);
	return __atomic_load_n(&counter, __ATOMIC_SEQ_CST) == 300000 ? 300000 : 0;
}

static long globalGroup(void)
{
	dispatch_group_t group = dispatch_group_create();
	__atomic_store_n(&counter, 0, __ATOMIC_SEQ_CST);
	for (int i = 0; i < 50000; i++)
		dispatch_group_async_f(group, dispatch_get_global_queue(0, 0), &counter, add);
	long late = dispatch_group_wait(group, dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC));
	if (late)
		return 0; // the group stays: its work may still run
	dispatch_release(group);
	return __atomic_load_n(&counter, __ATOMIC_SEQ_CST) == 50000 ? 50000 : 0;
}

static long apply(void)
{
	__atomic_store_n(&counter, 0, __ATOMIC_SEQ_CST);
	dispatch_apply_f(100000, dispatch_get_global_queue(0, 0), &counter, addIndex);
	return __atomic_load_n(&counter, __ATOMIC_SEQ_CST) == 100000L * 99999 / 2 ? 100000 : 0;
}

static void answer(void* context) { dispatch_semaphore_signal((dispatch_semaphore_t)context); }

static long roundTrip(void)
{
	dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
	dispatch_queue_t queue = dispatch_queue_create("speed.wake", NULL);
	for (int i = 0; i < 5000; i++) {
		dispatch_async_f(queue, semaphore, answer);
		if (dispatch_semaphore_wait(semaphore, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)))
			return 0;
	}
	dispatch_sync_f(queue, &counter, add); // the last signal has returned
	dispatch_release(queue);
	dispatch_release(semaphore);
	return 5000;
}

int main(void)
{
	measure("malloc 1-256 bytes", tiny);
	measure("malloc 1-15 KB", small);
	measure("malloc 200-600 KB", large);
	measure("calloc 512 bytes", zeroed);
	measure("realloc doubling", grow);
	measure("malloc, 4 threads", threads);
	measure("dispatch_async serial", serialAsync);
	measure("dispatch_sync serial", serialSync);
	measure("group async global", globalGroup);
	measure("dispatch_apply", apply);
	measure("async and wait", roundTrip);
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
