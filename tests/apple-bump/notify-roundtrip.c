// CFLAGS: -O1 -fblocks
// notify_post reaches a check token, a dispatch block and a state value of the same name.
#include <dispatch/dispatch.h>
#include <notify.h>
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

#define OK(c, what) do { if (!(c)) { printf("FAIL: %s\n", what); return 1; } } while (0)

int main(void)
{
	char name[64];
	snprintf(name, sizeof(name), "org.darlinghq.batch.%d", (int) getpid());
	int check, seen = 0, delivered;
	uint64_t state = 0;
	OK(notify_register_check(name, &check) == NOTIFY_STATUS_OK, "register_check");
	notify_check(check, &seen); // the first check always reports 1
	OK(notify_check(check, &seen) == NOTIFY_STATUS_OK && seen == 0, "nothing posted yet");
	dispatch_semaphore_t got = dispatch_semaphore_create(0);
	OK(notify_register_dispatch(name, &delivered, dispatch_get_global_queue(0, 0),
		^(int token) { (void) token; dispatch_semaphore_signal(got); }) == NOTIFY_STATUS_OK, "register_dispatch");
	OK(notify_set_state(check, 0x1122334455667788ULL) == NOTIFY_STATUS_OK, "set_state");
	OK(notify_post(name) == NOTIFY_STATUS_OK, "post");
	OK(dispatch_semaphore_wait(got, dispatch_time(DISPATCH_TIME_NOW, 10LL * NSEC_PER_SEC)) == 0, "block not called");
	OK(notify_check(check, &seen) == NOTIFY_STATUS_OK && seen == 1, "check does not see the post");
	OK(notify_get_state(check, &state) == NOTIFY_STATUS_OK && state == 0x1122334455667788ULL, "state differs");
	notify_cancel(check);
	notify_cancel(delivered);
	printf("PASS\n");
	return 0;
}
