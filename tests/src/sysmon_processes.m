// libsysmon: how a request is answered, and in Darling the rows for processes.
// A Mac gives a program without Apple's entitlement a table without rows, so the rows are only checked in Darling.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach_time.h>
#include <stdarg.h>
#include <unistd.h>
#include <xpc/xpc.h>

#ifndef ROOT
#define ROOT ""
#endif

static int failed;
#define CHECK(x) do { if (!(x)) { failed = 1; printf("FAILED line %d: %s\n", __LINE__, #x); } } while (0)

static id (*create)(uint32_t, void (^)(id, void *));
static void (*addOne)(id, uint32_t);
static void (*addList)(id, ...);
static void (*setInterval)(id, uint64_t);
static void (*execute)(id);
static void (*cancel)(id);
static size_t (*countOf)(id);
static void (*eachRow)(id, bool (^)(id));
static xpc_object_t (*valueOf)(id, uint32_t);
static void (*eachValue)(id, bool (^)(uint32_t, xpc_object_t));

// The number of answers within the time, and the last table.
static int answers(uint32_t type, double seconds, void (^prepare)(id request), id *last)
{
	__block int count = 0;
	__block id table = nil;
	NSObject *lock = [[NSObject alloc] init];
	id request = create(type, ^(id answer, void *unknown) {
		@synchronized (lock) {
			CHECK([NSStringFromClass([answer class]) isEqualToString:@"OS_sysmon_table"]);
			CHECK(!unknown);
			CHECK(![NSThread isMainThread]);
			count++;
			[table release];
			table = [answer retain];
		}
	});
	CHECK([NSStringFromClass([request class]) isEqualToString:@"OS_sysmon_request"]);
	if (!request) return 0;
	prepare(request);
	usleep(seconds * 1e6);
	int result;
	@synchronized (lock) {
		result = count;
		if (last) *last = [table retain];
	}
	return result;
}

int main(void)
{
	@autoreleasepool {
		void *library = dlopen(ROOT "/usr/lib/libsysmon.dylib", RTLD_NOW);
		if (!library) { printf("FAILED: %s\n", dlerror()); return 1; }
#define GET(variable, name) if (!(variable = dlsym(library, "sysmon_" name))) { puts("FAILED: no " name); return 1; }
		GET(create, "request_create") GET(addOne, "request_add_attribute") GET(addList, "request_add_attributes")
		GET(setInterval, "request_set_interval") GET(execute, "request_execute") GET(cancel, "request_cancel")
		GET(countOf, "table_get_count") GET(eachRow, "table_apply") GET(valueOf, "row_get_value") GET(eachValue, "row_apply")

		id table = nil;
		CHECK(answers(1, 1, ^(id r) { addOne(r, 4); execute(r); }, &table) == 1);
		__block size_t rows = 0;
		eachRow(table, ^bool(id row) { rows++; return true; });
		CHECK(rows == countOf(table));
		CHECK(answers(1, 1, ^(id r) { addOne(r, 4); execute(r); execute(r); }, NULL) == 1);
		CHECK(answers(1, 1, ^(id r) { addOne(r, 4); cancel(r); execute(r); }, NULL) == 1);
		CHECK(answers(2, 1, ^(id r) { addList(r, 24, 4, 1, 0); execute(r); }, NULL) == 1);
		CHECK(answers(1, 1, ^(id r) { addOne(r, 4); }, NULL) == 0);

#ifdef DARLING
		// Some CPU time, so that it cannot be 0.
		uint64_t end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) + 300 * NSEC_PER_MSEC;
		while (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) < end) {}
		CHECK(answers(1, 1, ^(id r) { addList(r, 4, 6, 12, 23, 24, 36, 100000, 0); execute(r); }, &table) == 1);
		__block int own = 0;
		eachRow(table, ^bool(id row) {
			xpc_object_t pid = valueOf(row, 4);
			CHECK(pid && xpc_get_type(pid) == XPC_TYPE_UINT64);
			if (!pid || xpc_uint64_get_value(pid) != getpid()) return true;
			own++;
			CHECK(xpc_uint64_get_value(valueOf(row, 6)) == getuid());
			xpc_object_t name = valueOf(row, 12);
			CHECK(name && xpc_get_type(name) == XPC_TYPE_STRING);
			// The kernel may shorten the name.
			const char *text = name ? xpc_string_get_string_ptr(name) : "";
			CHECK(*text && !strncmp(text, getprogname(), MIN(strlen(text), 15)));
			uint64_t time = xpc_uint64_get_value(valueOf(row, 23)) + xpc_uint64_get_value(valueOf(row, 24));
			CHECK(time >= 200 * NSEC_PER_MSEC && time < 60 * NSEC_PER_SEC);
			CHECK(xpc_uint64_get_value(valueOf(row, 36)) >= 1);
			CHECK(!valueOf(row, 100000) && !valueOf(row, 5));
			__block int values = 0;
			eachValue(row, ^bool(uint32_t attribute, xpc_object_t value) { values += value == valueOf(row, attribute); return true; });
			CHECK(values == 6);
			return true;
		});
		CHECK(own == 1);

		// Repeated answers, a new interval while the request runs, and the end of it.
		CHECK(answers(1, 2, ^(id r) { addOne(r, 4); setInterval(r, 100); execute(r); }, NULL) >= 5);
		CHECK(answers(1, 2, ^(id r) { addOne(r, 4); setInterval(r, 60000); execute(r); setInterval(r, 100); }, NULL) >= 5);
		CHECK(answers(1, 1, ^(id r) { addOne(r, 4); setInterval(r, 100); execute(r); cancel(r); }, NULL) <= 1);
#endif
		puts(failed ? "FAILED" : "PASS");
		return failed;
	}
}
