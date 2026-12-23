// CFLAGS: -framework AudioToolbox -DDARLING=1
//
// AudioWorkIntervalCreate: a thread with a time-constraint policy joins the new workgroup, starts and finishes
// intervals on it and leaves, which is what audio programs do with it.
#include <AudioToolbox/AudioToolbox.h>
#include <errno.h>
#include <mach/mach.h>
#include <mach/mach_time.h>
#include <mach/thread_policy.h>
#include <os/workgroup.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL: %s (line %d, errno %d)\n", #c, __LINE__, errno); failures++; } } while (0)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	mach_timebase_info_data_t timebase;
	mach_timebase_info(&timebase);
	uint32_t millisecond = (uint32_t)(1000000ull * timebase.denom / timebase.numer);
	thread_time_constraint_policy_data_t policy = { 10 * millisecond, 2 * millisecond, 5 * millisecond, TRUE };
	// The programs set the policy first. A refusal is only reported: joining is what is tested here.
	kern_return_t kr = thread_policy_set(mach_thread_self(), THREAD_TIME_CONSTRAINT_POLICY,
		(thread_policy_t)&policy, THREAD_TIME_CONSTRAINT_POLICY_COUNT);
	printf("thread_policy_set: %d\n", kr);

	os_workgroup_interval_t interval =
		AudioWorkIntervalCreate("darling test", OS_CLOCK_MACH_ABSOLUTE_TIME, NULL);
	EXPECT(interval != NULL);
	if (!interval)
		return 1;

	os_workgroup_join_token_s token;
	int joined = os_workgroup_join(interval, &token);
	printf("join: %d\n", joined);
	EXPECT(joined == 0);
	if (joined == 0) {
		for (int i = 0; i < 3; i++) {
			uint64_t now = mach_absolute_time();
			int started = os_workgroup_interval_start(interval, now, now + 10 * millisecond, NULL);
			printf("start %d: %d\n", i, started);
			EXPECT(started == 0);
			if (started == 0) {
				int finished = os_workgroup_interval_finish(interval, NULL);
				printf("finish %d: %d\n", i, finished);
				EXPECT(finished == 0);
			}
		}
		os_workgroup_leave(interval, &token);
	}
	os_release(interval);

	os_workgroup_interval_t unnamed = AudioWorkIntervalCreate(NULL, OS_CLOCK_MACH_ABSOLUTE_TIME, NULL);
	EXPECT(unnamed != NULL);
	if (unnamed)
		os_release(unnamed);

#ifdef DARLING
	errno = 0;
	EXPECT(AudioWorkIntervalCreate("other clock", (os_clockid_t)0, NULL) == NULL && errno == EINVAL);
#endif

	printf("%s\n", failures ? "FAILED" : "PASSED");
	return failures != 0;
}
