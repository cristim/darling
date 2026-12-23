#include <AudioToolbox/AudioWorkInterval.h>
#include <errno.h>
// For os_workgroup_interval_create, which libdispatch exports and only this private header declares.
#include <os/workgroup_private.h>

// The workgroup has libdispatch's default interval type, not an audio one: that needs a work interval that
// joins threads by itself, which darlingserver refuses.
os_workgroup_interval_t AudioWorkIntervalCreate(const char* name, os_clockid_t clock, os_workgroup_attr_t attr)
{
	// GUESS: another clock is refused. libdispatch does not check it and cannot tell time on any other.
	if (clock != OS_CLOCK_MACH_ABSOLUTE_TIME) {
		errno = EINVAL;
		return NULL;
	}
	// Apple asks for a NULL attr. GUESS: one that is not NULL is left to libdispatch to judge.
	return os_workgroup_interval_create(name, clock, attr);
}
