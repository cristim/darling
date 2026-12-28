// SPDX-License-Identifier: GPL-3.0-only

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
	void (^handler)(OS_sysmon_table *);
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

// TRACE BUILD, not for a pull request. Made-up values: attribute N is N MiB and grows by N KiB a second, so what the
// application shows names its attribute. The first row has everything, the others lack the attributes in their name.
static const int unknown[] = {2, 5, 13, 15, 44, 51, 55, 21, 22, 31, 32, 50, 52, 53, 54, 56, 59, 62, 66, 72, 73, 74};

static OS_sysmon_row *createRow(int number, int without1, int without2, BOOL process)
{
	static uint64_t start;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ start = mach_absolute_time(); });
	uint64_t time = nanoseconds(mach_absolute_time() - start);
	NSMutableDictionary *values = [[NSMutableDictionary alloc] init];
	for (int i = 1; i <= 80; i++) {
		xpc_object_t value;
		if (i == without1 || i == without2) continue;
		if (process && i == 4) value = xpc_uint64_create(1000 + number);
		else if (process && i == 6) value = xpc_uint64_create(getuid());
		else if (process && i == 12) {
			char name[32];
			if (without2) snprintf(name, sizeof(name), "%d.%d", without1, without2);
			else snprintf(name, sizeof(name), without1 ? "%d" : "all", without1);
			value = xpc_string_create(name);
		}
		else if (process && i == 23) value = xpc_uint64_create(time / 10);
		else if (process && i == 24) value = xpc_uint64_create(time / 20);
		else if (process && i == 36) value = xpc_uint64_create(100 + number);
		else value = xpc_uint64_create(((uint64_t)i << 20) + time / 1000000 * (i << 10) / 1000);
		[values setObject:(id)value forKey:[NSNumber numberWithInt:i]];
		xpc_release(value);
	}
	OS_sysmon_row *row = (OS_sysmon_row *)_os_object_alloc([OS_sysmon_row class], sizeof(Row));
	*valuesOf(row) = values;
	return row;
}

static void add(NSMutableArray *rows, int without1, int without2, BOOL process)
{
	OS_sysmon_row *row = createRow((int)[rows count], without1, without2, process);
	[rows addObject:row];
	[row release];
}

static NSArray *copyRows(BOOL processes)
{
	NSMutableArray *rows = [[NSMutableArray alloc] init];
	add(rows, 0, 0, processes);
	if (!processes) return rows;
	for (int i = 0; i < 7; i++) add(rows, unknown[i], 0, YES);
	for (int i = 7; i + 1 < 22; i += 2) add(rows, unknown[i], unknown[i + 1], YES);
	add(rows, unknown[21], 0, YES);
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
	static NSMutableIndexSet *seen;
	@synchronized([OS_sysmon_row class]) {
		if (!seen) seen = [[NSMutableIndexSet alloc] init];
		if (![seen containsIndex:attribute]) {
			[seen addIndex:attribute];
			fprintf(stderr, "SYSMON: value of %u\n", attribute);
		}
	}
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

OS_sysmon_request *sysmon_request_create(uint32_t type, void (^handler)(OS_sysmon_table *))
{
	if (type < 1 || type > 3 || !handler) {
		// macOS aborts for such a type, at the latest when an attribute is added.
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
		*rowsOf(table) = copyRows(r->type == SYSMON_REQUEST_PROCESSES);
		r->handler(table);
		[table release];
	}
}

static void setTimer(Request *r)
{
	uint64_t interval = MIN(r->interval, UINT32_MAX) * NSEC_PER_MSEC;
	dispatch_source_set_timer(r->timer, interval ? dispatch_time(DISPATCH_TIME_NOW, interval) : DISPATCH_TIME_FOREVER, interval, interval / 10);
}

static void start(OS_sysmon_request *request)
{
	Request *r = contents(request);
	if (r->timer || r->cancelled || !r->executed || !r->interval) return;
	r->timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, r->queue);
	// The handler keeps the request until the timer is cancelled.
	dispatch_source_set_event_handler(r->timer, ^{ answer(request); });
	setTimer(r);
	dispatch_resume(r->timer);
}

// GUESS: that answers repeat. A hosted Mac, which gives no rows at all, answers only once for every interval.
// Activity Monitor sets another interval right after it executes a request.
void sysmon_request_set_interval(OS_sysmon_request *request, uint64_t interval)
{
	if (!request) return;
	Request *r = contents(request);
	fprintf(stderr, "SYSMON: type %u interval %llu\n", r->type, interval);
	dispatch_async(r->queue, ^{
		r->interval = interval;
		if (r->timer) setTimer(r);
		else start(request);
	});
}

// Like macOS this answers once for a request without an interval, also if it was cancelled before or is executed again.
// macOS aborts for a request without attributes, here the rows have no values.
void sysmon_request_execute(OS_sysmon_request *request)
{
	if (!request) return;
	Request *r = contents(request);
	dispatch_async(r->queue, ^{
		if (r->executed) return;
		r->executed = YES;
		fprintf(stderr, "SYSMON: type %u asks for %s\n", r->type, [[r->attributes description] UTF8String]);
		if (0) NSLog(@"STUB: libsysmon has no rows for requests of type %u", r->type);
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
