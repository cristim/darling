// CFLAGS: -framework Foundation -framework Automator
// Copyright (C) 2026 Darling developers
//
// AMWorkflow's public document entry points (the SDK's AMWorkflow.h): -initWithContentsOfURL:error:
// returns nil and fills the error for a URL that holds no workflow, -writeToURL:error: returns NO and
// fills the error when the destination cannot be written, and the output error is optional. Both
// use only a path that does not exist, so the result does not depend on the workflow file format.
// Not yet run on macOS.
#import <Automator/Automator.h>
#include <stdio.h>

static int g_failures = 0;

#define CHECK(cond) do { \
	if (!(cond)) { \
		printf("FAIL %d: %s\n", __LINE__, #cond); \
		g_failures++; \
	} \
} while (0)

int main(void)
{
	@autoreleasepool {
		NSURL *missing = [NSURL fileURLWithPath:@"/nonexistent-darling-test/missing.workflow"];

		NSError *error = nil;
		AMWorkflow *loaded = [[AMWorkflow alloc] initWithContentsOfURL:missing error:&error];
		CHECK(loaded == nil);
		CHECK(error != nil);

		// The error argument may be NULL.
		AMWorkflow *loadedNoError = [[AMWorkflow alloc] initWithContentsOfURL:missing error:NULL];
		CHECK(loadedNoError == nil);

		AMWorkflow *workflow = [[[AMWorkflow alloc] init] autorelease];
		CHECK(workflow != nil);
		CHECK([workflow fileURL] == nil);

		error = nil;
		BOOL written = [workflow writeToURL:missing error:&error];
		CHECK(!written);
		CHECK(error != nil);
		CHECK([workflow writeToURL:missing error:NULL] == NO);

		printf("%s\n", g_failures == 0 ? "PASS" : "FAIL");
		return g_failures == 0 ? 0 : 1;
	}
}
