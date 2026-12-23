#ifndef AudioToolbox_AudioWorkInterval_h
#define AudioToolbox_AudioWorkInterval_h

// Workgroups need libdispatch, which the PowerPC slice does not have.
#if !defined(__ppc__) && !defined(__ppc64__)

#include <Availability.h>
#include <os/clock.h>
#include <os/object.h>
#include <os/workgroup.h>

__BEGIN_DECLS

// A new interval workgroup for the caller's real-time audio threads, released with os_release().
extern OS_OBJECT_RETURNS_RETAINED os_workgroup_interval_t _Nullable AudioWorkIntervalCreate(
	const char* _Nullable name, os_clockid_t clock, os_workgroup_attr_t _Nullable attr)
	API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

__END_DECLS

#endif

#endif
