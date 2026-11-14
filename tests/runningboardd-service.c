/**
 * This file is part of Darling.
 *
 * Copyright (C) 2026 Darling developers
 *
 * Darling is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * Darling is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Darling.  If not, see <http://www.gnu.org/licenses/>.
 */

// Guest test: com.apple.runningboard is registered with launchd and the stand-in daemon answers a request with an
// explicit reply instead of leaving the caller waiting. On a prefix without the daemon the lookup fails
// (bootstrap_look_up returns BOOTSTRAP_UNKNOWN_SERVICE) and the test fails.
// Only the stand-in's own behaviour is checked; nothing here claims to be the real RunningBoard protocol.

#include <mach/mach.h>
#include <servers/bootstrap.h>
#include <xpc/xpc.h>
#include <dispatch/dispatch.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static int failures = 0;

#define CHECK(condition, ...) do { if (!(condition)) { fprintf(stderr, "FAIL: " __VA_ARGS__); fputc('\n', stderr); ++failures; } } while (0)

int main(void) {
	mach_port_t port = MACH_PORT_NULL;
	kern_return_t status = bootstrap_look_up(bootstrap_port, "com.apple.runningboard", &port);
	CHECK(status == KERN_SUCCESS, "bootstrap_look_up(com.apple.runningboard) returned %d", status);

	// a watchdog turns a silent hang into a failure
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{
		fprintf(stderr, "FAIL: no reply from com.apple.runningboard within 30 seconds\n");
		_exit(1);
	});

	xpc_connection_t connection = xpc_connection_create_mach_service("com.apple.runningboard", NULL, 0);
	xpc_connection_set_event_handler(connection, ^(xpc_object_t event) {
		(void)event;
	});
	xpc_connection_resume(connection);

	// two requests on one connection: the daemon must keep answering after the first
	for (int i = 0; i < 2; ++i) {
		xpc_object_t request = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_string(request, "darling-test-request", "ping");
		xpc_object_t reply = xpc_connection_send_message_with_reply_sync(connection, request);
		CHECK(xpc_get_type(reply) == XPC_TYPE_DICTIONARY, "request %d: reply is not a dictionary", i);
		if (xpc_get_type(reply) == XPC_TYPE_DICTIONARY) {
			CHECK(xpc_dictionary_get_string(reply, "darling-error") != NULL, "request %d: reply has no darling-error string", i);
		}
		xpc_release(request);
		xpc_release(reply);
	}

	if (failures == 0) {
		printf("PASS: com.apple.runningboard is registered and answers requests with an explicit reply\n");
	}
	return failures ? 1 : 0;
}
