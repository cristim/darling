// CFLAGS: -framework AudioToolbox
//
// Prints only. One thing changes per block; each block first shows that the plain call works.
#include <AudioToolbox/AudioToolbox.h>
#include <errno.h>
#include <mach/mach.h>
#include <mach/thread_policy.h>
#include <mach/mach_time.h>
#include <os/workgroup.h>
#include <stdio.h>
#include <unistd.h>

static os_workgroup_interval_t make(const char *what, const char *name, os_clockid_t clock, os_workgroup_attr_t attr)
{
	errno = 0;
	os_workgroup_interval_t w = AudioWorkIntervalCreate(name, clock, attr);
	printf("%s: %s errno %d\n", what, w ? "object" : "NULL", errno);
	return w;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	os_workgroup_interval_t w = make("plain", "probe", OS_CLOCK_MACH_ABSOLUTE_TIME, NULL);
	if (!w)
		return 0;
	printf("max parallel threads: %d\n", os_workgroup_max_parallel_threads(w, NULL));

	// No time-constraint policy, unlike the test: separates whether join and start need one.
	os_workgroup_join_token_s token;
	int joined = os_workgroup_join(w, &token);
	printf("join without policy: %d\n", joined);
	if (joined == 0) {
		printf("finish before start: %d\n", os_workgroup_interval_finish(w, NULL));
		uint64_t now = mach_absolute_time();
		int started = os_workgroup_interval_start(w, now, now + 240000, NULL);
		printf("start without policy: %d\n", started);
		if (started == 0)
			printf("finish: %d\n", os_workgroup_interval_finish(w, NULL));
		os_workgroup_leave(w, &token);
	}
	os_release(w);

	// The same join, after giving this thread a time-constraint policy.
	mach_timebase_info_data_t timebase;
	mach_timebase_info(&timebase);
	uint32_t ms = (uint32_t)(1000000ull * timebase.denom / timebase.numer);
	thread_time_constraint_policy_data_t policy = { 10 * ms, 2 * ms, 5 * ms, TRUE };
	printf("thread_policy_set: %d\n", thread_policy_set(mach_thread_self(), THREAD_TIME_CONSTRAINT_POLICY,
		(thread_policy_t)&policy, THREAD_TIME_CONSTRAINT_POLICY_COUNT));
	w = make("plain, with policy", "probe", OS_CLOCK_MACH_ABSOLUTE_TIME, NULL);
	if (w) {
		joined = os_workgroup_join(w, &token);
		printf("join with policy: %d\n", joined);
		if (joined == 0)
			os_workgroup_leave(w, &token);
		os_release(w);
	}

	os_workgroup_attr_s empty = OS_WORKGROUP_ATTR_INITIALIZER_DEFAULT;
	w = make("default-initialised attr", "probe", OS_CLOCK_MACH_ABSOLUTE_TIME, &empty);
	if (w)
		os_release(w);

	// Riskiest last: a clock that is not in the public enumeration.
	w = make("clock 0", "probe", (os_clockid_t)0, NULL);
	if (w)
		os_release(w);
	return 0;
}
