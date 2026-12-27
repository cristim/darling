/*
This file is part of Darling.

Copyright (C) 2017 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#include "private.h"
#include <libproc.h>
#include <mach/mach_time.h>
#include <stdarg.h>

// The runtime does not know that OS_object keeps its reference counts behind the isa, so these are not instance
// variables: they would overlap the counts.
#define HEADER _OS_OBJECT_HEADER(void *isa, referenceCount, externalReferenceCount)

typedef struct {
	HEADER;
	uint32_t type;
	void (^handler)(OS_sysmon_table *, void *);
	NSMutableIndexSet *attributes;
	uint64_t interval;
	BOOL executed, cancelled;
	dispatch_queue_t queue;
	dispatch_source_t timer;
} Request;

typedef struct {
	HEADER;
	NSArray *rows;
} Table;

typedef struct {
	HEADER;
	NSDictionary *values;
} Row;

static Request *contents(OS_sysmon_request *request)
{
	return (Request *)request;
}

static NSArray **rowsOf(OS_sysmon_table *table)
{
	return &((Table *)table)->rows;
}

static NSDictionary **valuesOf(OS_sysmon_row *row)
{
	return &((Row *)row)->values;
}

// MARK: Rows and tables

static uint64_t nanoseconds(uint64_t time)
{
	static mach_timebase_info_data_t base;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ mach_timebase_info(&base); });
	return time / base.denom * base.numer + time % base.denom * base.numer / base.denom;
}

// NULL if the meaning of the attribute is not known.
static xpc_object_t createValue(const struct proc_taskallinfo *info, NSUInteger attribute)
{
	char name[sizeof(info->pbsd.pbi_name) + 1] = "";
	switch (attribute) {
		case SYSMON_PROCESS_PID: return xpc_uint64_create(info->pbsd.pbi_pid);
		case SYSMON_PROCESS_UID: return xpc_uint64_create(info->pbsd.pbi_uid);
		case SYSMON_PROCESS_NAME:
			if (info->pbsd.pbi_name[0]) strlcpy(name, info->pbsd.pbi_name, sizeof(info->pbsd.pbi_name));
			else strlcpy(name, info->pbsd.pbi_comm, sizeof(info->pbsd.pbi_comm));
			return xpc_string_create(name);
		// GUESS: which of the two is which. Activity Monitor adds them up.
		case SYSMON_PROCESS_USER_TIME: return xpc_uint64_create(nanoseconds(info->ptinfo.pti_total_user));
		case SYSMON_PROCESS_SYSTEM_TIME: return xpc_uint64_create(nanoseconds(info->ptinfo.pti_total_system));
		case SYSMON_PROCESS_THREADS: return xpc_uint64_create(info->ptinfo.pti_threadnum);
		default: return NULL;
	}
}

static OS_sysmon_row *createRow(const struct proc_taskallinfo *info, NSIndexSet *attributes)
{
	NSMutableDictionary *values = [[NSMutableDictionary alloc] init];
	[attributes enumerateIndexesUsingBlock:^(NSUInteger attribute, BOOL *stop) {
		xpc_object_t value = createValue(info, attribute);
		if (!value) return;
		[values setObject:(id)value forKey:[NSNumber numberWithUnsignedInteger:attribute]];
		xpc_release(value);
	}];
	OS_sysmon_row *row = (OS_sysmon_row *)_os_object_alloc([OS_sysmon_row class], sizeof(Row));
	*valuesOf(row) = values;
	return row;
}

static NSArray *copyProcesses(NSIndexSet *attributes)
{
	NSMutableArray *rows = [[NSMutableArray alloc] init];
	int size = proc_listallpids(NULL, 0);
	if (size <= 0) return rows;
	NSMutableData *pids = [NSMutableData dataWithLength:size * sizeof(pid_t)];
	int count = proc_listallpids([pids mutableBytes], (int)[pids length]);
	for (int i = 0; i < count; i++) {
		struct proc_taskallinfo info;
		// A process may have ended by now.
		if (proc_pidinfo(((const pid_t *)[pids bytes])[i], PROC_PIDTASKALLINFO, 0, &info, sizeof(info)) != sizeof(info)) continue;
		OS_sysmon_row *row = createRow(&info, attributes);
		[rows addObject:row];
		[row release];
	}
	return rows;
}

void _sysmon_row_dispose(OS_sysmon_row *row)
{
	[*valuesOf(row) release];
}

void _sysmon_table_dispose(OS_sysmon_table *table)
{
	[*rowsOf(table) release];
}

size_t sysmon_table_get_count(OS_sysmon_table *table)
{
	return table ? [*rowsOf(table) count] : 0;
}

// What the result of the block means is not known, here and for rows.
void sysmon_table_apply(OS_sysmon_table *table, bool (^block)(OS_sysmon_row *))
{
	if (!table) return;
	for (OS_sysmon_row *row in *rowsOf(table)) block(row);
}

xpc_object_t sysmon_row_get_value(OS_sysmon_row *row, uint32_t attribute)
{
	return row ? (xpc_object_t)[*valuesOf(row) objectForKey:[NSNumber numberWithUnsignedInteger:attribute]] : NULL;
}

void sysmon_row_apply(OS_sysmon_row *row, bool (^block)(uint32_t, xpc_object_t))
{
	if (!row) return;
	[*valuesOf(row) enumerateKeysAndObjectsUsingBlock:^(NSNumber *attribute, id value, BOOL *stop) {
		block([attribute unsignedIntValue], (xpc_object_t)value);
	}];
}

// MARK: Requests

OS_sysmon_request *sysmon_request_create(uint32_t type, void (^handler)(OS_sysmon_table *, void *))
{
	if (type < 1 || type > 3 || !handler) {
		// macOS aborts.
		NSLog(@"sysmon_request_create: %u is not a type of request, or there is no handler", type);
		return nil;
	}
	OS_sysmon_request *request = (OS_sysmon_request *)_os_object_alloc([OS_sysmon_request class], sizeof(Request));
	Request *r = contents(request);
	r->type = type;
	r->handler = [handler copy];
	r->attributes = [[NSMutableIndexSet alloc] init];
	r->queue = dispatch_queue_create("org.darlinghq.sysmon", NULL);
	return request;
}

void _sysmon_request_dispose(OS_sysmon_request *request)
{
	Request *r = contents(request);
	[r->handler release];
	[r->attributes release];
	if (r->timer) dispatch_release(r->timer);
	dispatch_release(r->queue);
}

void sysmon_request_add_attribute(OS_sysmon_request *request, uint32_t attribute)
{
	if (!request) return;
	// Not dispatch_sync: a handler may call this.
	dispatch_async(contents(request)->queue, ^{ [contents(request)->attributes addIndex:attribute]; });
}

void sysmon_request_add_attributes(OS_sysmon_request *request, ...)
{
	va_list list;
	va_start(list, request);
	for (uint32_t attribute; (attribute = va_arg(list, uint32_t));) sysmon_request_add_attribute(request, attribute);
	va_end(list);
}

static void answer(OS_sysmon_request *request)
{
	@autoreleasepool {
		Request *r = contents(request);
		OS_sysmon_table *table = (OS_sysmon_table *)_os_object_alloc([OS_sysmon_table class], sizeof(Table));
		*rowsOf(table) = r->type == SYSMON_REQUEST_PROCESSES ? copyProcesses(r->attributes) : [[NSArray alloc] init];
		r->handler(table, NULL);
		[table release];
	}
}

static void setTimer(Request *r)
{
	uint64_t interval = MIN(r->interval, UINT32_MAX) * NSEC_PER_MSEC;
	dispatch_source_set_timer(r->timer, dispatch_time(DISPATCH_TIME_NOW, interval), interval, interval / 10);
}

static void start(OS_sysmon_request *request)
{
	Request *r = contents(request);
	if (r->timer || r->cancelled || !r->executed || !r->interval) return;
	r->timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, r->queue);
	// The timer keeps the request until it is cancelled.
	[request retain];
	dispatch_source_set_event_handler(r->timer, ^{ if (!r->cancelled) answer(request); });
	dispatch_source_set_cancel_handler(r->timer, ^{ [request release]; });
	setTimer(r);
	dispatch_resume(r->timer);
}

// GUESS: that answers repeat. A hosted Mac, which gives no rows at all, answers only once for every interval.
// Activity Monitor sets a new interval, for a request that already runs, after the first answer.
void sysmon_request_set_interval(OS_sysmon_request *request, uint64_t interval)
{
	if (!request) return;
	Request *r = contents(request);
	dispatch_async(r->queue, ^{
		r->interval = interval;
		if (r->timer && interval) setTimer(r);
		else start(request);
	});
}

// Like macOS this answers once for a request without an interval, also if it was cancelled before or is executed again.
void sysmon_request_execute(OS_sysmon_request *request)
{
	if (!request) return;
	Request *r = contents(request);
	dispatch_async(r->queue, ^{
		if (r->executed) return;
		r->executed = YES;
		if (r->type != SYSMON_REQUEST_PROCESSES) NSLog(@"STUB: libsysmon has no rows for requests of type %u", r->type);
		answer(request);
		start(request);
	});
}

void sysmon_request_cancel(OS_sysmon_request *request)
{
	if (!request) return;
	Request *r = contents(request);
	dispatch_async(r->queue, ^{
		if (r->cancelled) return;
		r->cancelled = YES;
		if (r->timer) dispatch_source_cancel(r->timer);
		(void)request;
	});
}

id sysmon_retain(id object)
{
	return [object retain];
}

void sysmon_release(id object)
{
	[object release];
}

// MARK: Stubs

#define STUB(name) \
	void *name(void) \
	{ \
		NSLog(@"STUB: " #name " does nothing"); \
		return NULL; \
	}
STUB(sysmon_copy_process_info)
STUB(sysmon_request_alloc)
STUB(sysmon_request_set_flags)
STUB(sysmon_row_alloc)
STUB(sysmon_table_alloc)
STUB(sysmon_table_copy_row)
STUB(sysmon_table_get_row)
STUB(sysmon_table_get_timestamp)
