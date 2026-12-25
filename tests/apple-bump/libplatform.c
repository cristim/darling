// CFLAGS: -O1 -Wno-deprecated-declarations
// libplatform: locks between threads, atomic queues, jumps with and without the signal mask, and memory functions.
#include <libkern/OSAtomic.h>
#include <os/lock.h>
#include <pthread.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>

enum { threads = 8, rounds = 20000 };

static int bad;
static os_unfair_lock unfairLock = OS_UNFAIR_LOCK_INIT;
static OSSpinLock spinLock = OS_SPINLOCK_INIT;
static long unfairCount, spinCount;
static volatile int32_t atomicCount;
static OSQueueHead queue = OS_ATOMIC_QUEUE_INIT;
static struct node { struct node* next; int value; } nodes[threads * 100];

static void expect(int ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	bad |= !ok;
}

static void* work(void* argument)
{
	struct node* own = argument;

	for (int i = 0; i < rounds; i++) {
		os_unfair_lock_lock(&unfairLock);
		unfairCount++;
		os_unfair_lock_unlock(&unfairLock);
		OSSpinLockLock(&spinLock);
		spinCount++;
		OSSpinLockUnlock(&spinLock);
		OSAtomicIncrement32Barrier(&atomicCount);
	}
	for (int i = 0; i < 100; i++)
		OSAtomicEnqueue(&queue, &own[i], offsetof(struct node, next));
	return NULL;
}

static int blocked(int signal)
{
	sigset_t mask;

	pthread_sigmask(SIG_BLOCK, NULL, &mask);
	return sigismember(&mask, signal);
}

static void jumps(void)
{
	static sigjmp_buf withMask, withoutMask;
	static jmp_buf plain;
	sigset_t usr1;
	volatile int passes = 0;
	int value;

	sigemptyset(&usr1);
	sigaddset(&usr1, SIGUSR1);
	value = sigsetjmp(withMask, 1);
	if (!value) {
		pthread_sigmask(SIG_BLOCK, &usr1, NULL);
		siglongjmp(withMask, 7);
	}
	expect(value == 7 && !blocked(SIGUSR1), "siglongjmp restores the signal mask");
	value = sigsetjmp(withoutMask, 0);
	if (!value) {
		pthread_sigmask(SIG_BLOCK, &usr1, NULL);
		siglongjmp(withoutMask, 8);
	}
	expect(value == 8 && blocked(SIGUSR1), "siglongjmp without a saved mask leaves it alone");
	pthread_sigmask(SIG_UNBLOCK, &usr1, NULL);
	value = _setjmp(plain);
	if (!passes++)
		_longjmp(plain, 0);
	expect(value == 1 && passes == 2, "longjmp turns 0 into 1");
}

int main(void)
{
	pthread_t ids[threads];
	char text[] = "0123456789", copy[32];
	long sum = 0;
	int count = 0;

	for (int i = 0; i < threads * 100; i++)
		nodes[i].value = i;
	for (int i = 0; i < threads; i++)
		pthread_create(&ids[i], NULL, work, nodes + i * 100);
	for (int i = 0; i < threads; i++)
		pthread_join(ids[i], NULL);
	expect(unfairCount == (long)threads * rounds, "os_unfair_lock protects a counter");
	expect(spinCount == (long)threads * rounds, "OSSpinLock protects a counter");
	expect(atomicCount == threads * rounds, "OSAtomicIncrement32Barrier counts all");
	for (struct node* item; (item = OSAtomicDequeue(&queue, offsetof(struct node, next)));) {
		sum += item->value;
		count++;
	}
	expect(count == threads * 100 && sum == (long)count * (count - 1) / 2, "the atomic queue returns every element once");
	expect(os_unfair_lock_trylock(&unfairLock) && OSSpinLockTry(&spinLock), "both locks are free");
	os_unfair_lock_assert_owner(&unfairLock);
	os_unfair_lock_unlock(&unfairLock);
	OSSpinLockUnlock(&spinLock);
	jumps();
	memmove(text + 2, text, 8);
	expect(!strcmp(text, "0101234567"), "memmove to a higher overlapping address");
	memmove(text, text + 2, 8);
	expect(!strcmp(text, "0123456767"), "memmove to a lower overlapping address");
	memset_pattern4(copy, "abcd", 10);
	expect(!memcmp(copy, "abcdabcdab", 10), "memset_pattern4 with a partial pattern");
	expect(strlcpy(copy, "darling", 5) == 7 && !strcmp(copy, "darl"), "strlcpy cuts and returns the full length");
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
