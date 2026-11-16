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

// The com.apple.frontboard.systemappservices Mach service, as far as Darling needs it.
//
// Mac Catalyst apps look this service up while UIKit starts and send it three messages that expect a reply; without a
// service registered under the name, UIKit throws "UISApplicationSupportClient must be invalidated before deallocation".
// Nothing we may read documents the protocol, so this daemon is deliberately minimal and loud:
//   - it owns the Mach service name, accepts connections, and answers every message that expects a reply with an empty
//     dictionary. GUESS: the real reply shape is not in the public documentation; the empty reply is the simplest answer
//     that makes the client carry on, not a claim about what the system service sends;
//   - it never implements any operation, so every selector (the bsxpc_SEL string) is logged as unknown;
//   - it logs one line per kind of message, key names and value types only (messages.c), and a table of counts when a
//     client disconnects, so the protocol can be learned from what clients send.
// launchd starts the daemon on the first contact (the plist has no RunAtLoad), so processes that never use the service
// never start it. The daemon keeps no per-client state.
//
// Logging. By default the daemon writes nothing anyone can read: the lines go to stderr, and a launchd job without a
// StandardErrorPath has nowhere to send them (the plist sets none, because a file written by default is not wanted). The
// only readable log is the opt-in one. Diagnostic learning mode, off by default: with the environment variable
// DARLING_SYSTEMAPPSERVICESD_LOG=1 in the environment launchd starts the daemon with, stderr is redirected to
// /var/log/systemappservicesd.log (appended), and the daemon exits with an error line on its original stderr if that file
// cannot be opened. In both modes only key names, value types and the cleaned selector are logged, never other values.
//
// Test: tests/src/systemappservicesd-service.c

#include <dispatch/dispatch.h>
#include <xpc/xpc.h>
#include <xpc/connection.h>

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "messages.h"

#define SERVICE_NAME "com.apple.frontboard.systemappservices"
#define LOG_PATH "/var/log/systemappservicesd.log"
#define LOG_FILE_ENV "DARLING_SYSTEMAPPSERVICESD_LOG"

static void handle_peer_event(xpc_connection_t peer, xpc_object_t event) {
	xpc_type_t type = xpc_get_type(event);
	if (type == XPC_TYPE_DICTIONARY) {
		xpc_object_t reply = xpc_dictionary_create_reply(event);
		messages_record(peer, event, reply != NULL);
		if (reply != NULL) {
			xpc_connection_send_message(peer, reply);
			xpc_release(reply);
		}
	} else if (event == XPC_ERROR_CONNECTION_INVALID || event == XPC_ERROR_CONNECTION_INTERRUPTED) {
		messages_log("pid %d: connection ended (%s)", (int)xpc_connection_get_pid(peer), event == XPC_ERROR_CONNECTION_INVALID ? "invalid" : "interrupted");
		messages_log_table();
	} else if (event == XPC_ERROR_TERMINATION_IMMINENT) {
		messages_log("pid %d: termination imminent, ignored", (int)xpc_connection_get_pid(peer));
	} else {
		messages_log("pid %d: unexpected event of a kind other than dictionary or connection error, ignored", (int)xpc_connection_get_pid(peer));
	}
}

int main(void) {
	const char* log_to_file = getenv(LOG_FILE_ENV);
	if (log_to_file != NULL && strcmp(log_to_file, "1") == 0) {
		// open first, redirect after: a failure is reported on the original stderr instead of a closed stream
		FILE* log_file = fopen(LOG_PATH, "a");
		if (log_file == NULL) {
			fprintf(stderr, "systemappservicesd: cannot open " LOG_PATH " (%s) although " LOG_FILE_ENV "=1; exiting\n", strerror(errno));
			return 1;
		}
		if (dup2(fileno(log_file), STDERR_FILENO) < 0) {
			fprintf(stderr, "systemappservicesd: cannot redirect stderr to " LOG_PATH " (%s); exiting\n", strerror(errno));
			return 1;
		}
		fclose(log_file);
	}

	dispatch_queue_t queue = dispatch_queue_create("org.darlinghq.systemappservicesd.connections", DISPATCH_QUEUE_CONCURRENT);
	xpc_connection_t server = xpc_connection_create_mach_service(SERVICE_NAME, queue, XPC_CONNECTION_MACH_SERVICE_LISTENER);
	if (server == NULL) {
		messages_log("could not create the listener for " SERVICE_NAME);
		return 1;
	}

	xpc_connection_set_event_handler(server, ^(xpc_object_t event) {
		if (xpc_get_type(event) == XPC_TYPE_CONNECTION) {
			xpc_connection_t peer = event;
			xpc_connection_set_target_queue(peer, queue);
			xpc_connection_set_event_handler(peer, ^(xpc_object_t peer_event) {
				handle_peer_event(peer, peer_event);
			});
			xpc_connection_resume(peer);
		} else if (event == XPC_ERROR_CONNECTION_INVALID) {
			// the service name is gone (launchd shutting down): nothing left to serve
			messages_log("listener invalidated, exiting");
			exit(0);
		} else {
			messages_log("unexpected event on the listener, ignored");
		}
	});
	xpc_connection_resume(server);

	dispatch_main();
}
