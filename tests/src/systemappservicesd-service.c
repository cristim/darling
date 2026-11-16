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

// Guest test for the com.apple.frontboard.systemappservices stand-in (src/systemappservicesd). A client opens the service
// the way UIKit does, through xpc_endpoint_create_bs_named, sends the three kinds of message observed from Mac Catalyst
// apps (key names and value types only; the values here are made up), and checks that
//   - the endpoint exists and every message that expects a reply gets a dictionary reply, within a bound;
//   - the daemon logged each kind once, by key names, value types and selector, and counted the repeat;
//   - no value other than the selector reached the log (the string values here are sentinels);
//   - a message that expects no reply is logged as such and gets none.
// Prints "PASS: ..." and exits 0, or prints "FAIL: ..." lines and exits 1. The log is /var/log/systemappservicesd.log.
// Without libxpc resolving bs-named endpoints the endpoint is NULL; without the daemon registered it is NULL as well.

#include <dispatch/dispatch.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#include <xpc/xpc.h>

#define SERVICE "com.apple.frontboard.systemappservices"
#define LOG_PATH "/var/log/systemappservicesd.log"
#define SENTINEL "SENTINEL-USER-DATA"

// private API, not in the public SDK
xpc_endpoint_t xpc_endpoint_create_bs_named(const char* name, uint64_t flags, uint8_t* out_type);

static int failures = 0;
#define CHECK(condition, ...) do { if (!(condition)) { fprintf(stderr, "FAIL: " __VA_ARGS__); fputc('\n', stderr); ++failures; } } while (0)

static xpc_object_t exchange(xpc_connection_t connection, xpc_object_t message, const char* what) {
	dispatch_semaphore_t done = dispatch_semaphore_create(0);
	__block xpc_object_t answer = NULL;
	xpc_connection_send_message_with_reply(connection, message, dispatch_queue_create("reply", NULL), ^(xpc_object_t reply) {
		answer = xpc_retain(reply);
		dispatch_semaphore_signal(done);
	});
	if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) != 0) {
		fprintf(stderr, "FAIL: no reply to the %s message within 10 s\n", what);
		++failures;
		return NULL;
	}
	if (xpc_get_type(answer) != XPC_TYPE_DICTIONARY) {
		fprintf(stderr, "FAIL: the reply to the %s message is not a dictionary (it is an error or another type)\n", what);
		++failures;
		return NULL;
	}
	return answer;
}

static char* read_log(void) {
	FILE* file = fopen(LOG_PATH, "r");
	if (file == NULL) {
		return NULL;
	}
	size_t size = 0, capacity = 1 << 16;
	char* text = malloc(capacity);
	size_t n;
	while ((n = fread(text + size, 1, capacity - size - 1, file)) > 0) {
		size += n;
		if (size + 1 >= capacity) {
			capacity *= 2;
			text = realloc(text, capacity);
		}
	}
	text[size] = '\0';
	fclose(file);
	return text;
}

// the number of log lines that contain every one of the needles
static int count_lines(const char* text, const char* a, const char* b) {
	int found = 0;
	for (const char* line = text; *line != '\0';) {
		const char* end = strchr(line, '\n');
		size_t length = end != NULL ? (size_t)(end - line) : strlen(line);
		char* copy = strndup(line, length);
		if (strstr(copy, a) != NULL && (b == NULL || strstr(copy, b) != NULL)) {
			++found;
		}
		free(copy);
		line += length + (end != NULL ? 1 : 0);
	}
	return found;
}

// The client half, run in a child process: the daemon writes its table of counts when the connection ends, and a cancelled
// connection is only seen as ended once the client process exits.
static int run_client(void) {
	uint8_t type = 0xAA;
	xpc_endpoint_t endpoint = xpc_endpoint_create_bs_named(SERVICE, 0, &type);
	if (endpoint == NULL) {
		fprintf(stderr, "FAIL: no endpoint for %s (libxpc does not resolve it, or the service is not registered)\n", SERVICE);
		return 1;
	}
	xpc_connection_t connection = xpc_connection_create_from_endpoint(endpoint);
	xpc_connection_set_event_handler(connection, ^(xpc_object_t event) { (void)event; });
	xpc_connection_resume(connection);

	char selector[64];
	snprintf(selector, sizeof(selector), "darlingTestSelector%ld:", (long)getpid());

	// message 1: only the "bsxpc" key
	xpc_object_t m1 = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(m1, "bsxpc", SENTINEL);
	xpc_object_t r1 = exchange(connection, m1, "first");
	CHECK(r1 == NULL || xpc_dictionary_get_count(r1) == 0, "the reply to the first message is not the empty dictionary");

	// message 2: "bsxpc", a call id, and a context holding a nested message
	xpc_object_t m2 = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(m2, "bsxpc", SENTINEL);
	xpc_dictionary_set_uint64(m2, "bsxpc_CID", 1);
	xpc_dictionary_set_bool(m2, "bsxpc_CIDr", true);
	xpc_object_t context = xpc_dictionary_create(NULL, NULL, 0);
	xpc_object_t inner = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(inner, "s", SENTINEL);
	xpc_dictionary_set_string(inner, "lp", SENTINEL);
	xpc_object_t client_context = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_value(inner, "clientContext", client_context);
	xpc_dictionary_set_value(context, "message", inner);
	xpc_dictionary_set_string(context, "bsx_class", SENTINEL);
	xpc_dictionary_set_value(m2, "bsxpc_context", context);
	xpc_object_t r2 = exchange(connection, m2, "second");
	CHECK(r2 == NULL || xpc_dictionary_get_count(r2) == 0, "the reply to the second message is not the empty dictionary");

	// message 3: a call with a selector and one argument; sent twice
	for (int round = 0; round < 2; ++round) {
		xpc_object_t m3 = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_uint64(m3, "bsxpc_CID", 2);
		xpc_dictionary_set_bool(m3, "bsxpc_CIDr", true);
		xpc_dictionary_set_string(m3, "bsxpc_SEL", selector);
		xpc_object_t argument = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_int64(argument, "supportedInterfaceOrientations", 30);
		xpc_object_t families = xpc_array_create(NULL, 0);
		xpc_array_set_int64(families, XPC_ARRAY_APPEND, 2);
		xpc_dictionary_set_value(argument, "deviceFamilies", families);
		xpc_dictionary_set_bool(argument, "requiresFullScreen", false);
		xpc_dictionary_set_double(argument, "usableDisplaySizeHint_w", 100.5);
		xpc_dictionary_set_string(argument, "bsx_class", SENTINEL);
		xpc_dictionary_set_value(m3, "1", argument);
		xpc_object_t r3 = exchange(connection, m3, "third");
		CHECK(r3 == NULL || xpc_dictionary_get_count(r3) == 0, "the reply to the third message is not the empty dictionary");
	}

	// message 4: no reply expected
	xpc_object_t m4 = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(m4, "darlingTestNoReply", SENTINEL);
	xpc_connection_send_message(connection, m4);

	xpc_connection_cancel(connection);
	return failures == 0 ? 0 : 1;
}

int main(void) {
	pid_t client = fork();
	if (client < 0) {
		fprintf(stderr, "FAIL: fork failed\n");
		return 1;
	}
	if (client == 0) {
		_exit(run_client());
	}
	int status = 0;
	waitpid(client, &status, 0);
	CHECK(WIFEXITED(status) && WEXITSTATUS(status) == 0, "the client half failed (see above)");

	char selector[64];
	snprintf(selector, sizeof(selector), "darlingTestSelector%ld:", (long)client);
	char* log = NULL;
	for (int i = 0; i < 100; ++i) {
		free(log);
		log = read_log();
		if (log != NULL && count_lines(log, "table: kind", selector) > 0) {
			break;
		}
		usleep(100000);
	}
	if (log == NULL) {
		fprintf(stderr, "FAIL: %s cannot be read: the daemon did not log\n", LOG_PATH);
		return 1;
	}

	CHECK(count_lines(log, "bsxpc:string", "reply expected") >= 1, "no log line for the first kind (key bsxpc:string)");
	CHECK(count_lines(log, "bsxpc_context:{bsx_class:string,message:{clientContext:{},lp:string,s:string}}", "bsxpc_CID:uint64") >= 1,
		"the second kind is not logged with its nested key names and types");
	CHECK(count_lines(log, "bsxpc_SEL:string", selector) == 1, "the third kind is not logged exactly once");
	CHECK(count_lines(log, "1:{bsx_class:string,deviceFamilies:array[1] of int64,", selector) == 1,
		"the third kind does not describe its nested argument (names, types, array element type)");
	CHECK(count_lines(log, "unknown", selector) >= 1, "the selector is not listed as unknown");
	CHECK(count_lines(log, "reply not expected", "darlingTestNoReply:string") >= 1,
		"the message that expects no reply is not logged as such");
	CHECK(count_lines(log, "table: kind", "seen 2 times, reply expected, selector darlingTestSelector") >= 1, "the repeated third kind is not counted twice in the table");
	CHECK(strstr(log, SENTINEL) == NULL, "a message value reached the log");
	CHECK(count_lines(log, "GUESS", "reply shape unknown") >= 1, "the log does not mark the reply shape as a guess");

	if (failures == 0) {
		puts("PASS: systemappservicesd answers the three observed kinds with empty replies and logs key names, types and selector once per kind");
		return 0;
	}
	return 1;
}
