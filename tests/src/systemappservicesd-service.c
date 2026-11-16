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
//   - a message that expects no reply is logged as such and gets none;
// then sends hostile input and checks each guard of the logger: a selector that is not a string, key names with control and
// high bytes and an embedded newline, a dictionary with more than 32 keys, key names of 47, 48 and 49 characters,
// descriptions of 1535, 1536 and 1537 characters (the buffer limit is 1536), a hostile selector (newline, escape and high
// bytes, over-long: the only value the daemon logs), and 70 distinct kinds (the table keeps 64; replies stay empty
// dictionaries and the table does not grow). A second client then connects after the first has gone: the daemon must have
// survived the disconnect (a crash would show as a restarted daemon, which re-announces a kind it already knew).
//
// Two modes. Without arguments the guest must have been started with DARLING_SYSTEMAPPSERVICESD_LOG=1 in its environment
// (diagnostic learning mode), so the daemon appends to /var/log/systemappservicesd.log, which the test reads; the daemon
// must be fresh (one guest boot) because the table of kinds is per daemon process. With the argument "default" the guest
// is started without the variable and the test checks that replies work and that no log file is created.
// Prints "PASS: ..." and exits 0, or prints "FAIL: ..." lines and exits 1.
// Without libxpc resolving bs-named endpoints the endpoint is NULL; without the daemon registered it is NULL as well.

#include <dispatch/dispatch.h>
#include <stdbool.h>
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
	static dispatch_queue_t reply_queue;
	if (reply_queue == NULL) {
		reply_queue = dispatch_queue_create("reply", NULL);
	}
	xpc_connection_send_message_with_reply(connection, message, reply_queue, ^(xpc_object_t reply) {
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

static void expect_empty_reply(xpc_connection_t connection, xpc_object_t message, const char* what) {
	xpc_object_t reply = exchange(connection, message, what);
	CHECK(reply == NULL || xpc_dictionary_get_count(reply) == 0, "the reply to the %s message is not the empty dictionary", what);
}

// the first log line that contains the needle, or NULL (the caller frees it)
static char* line_with(const char* text, const char* needle) {
	for (const char* line = text; *line != '\0';) {
		const char* end = strchr(line, '\n');
		size_t length = end != NULL ? (size_t)(end - line) : strlen(line);
		char* copy = strndup(line, length);
		if (strstr(copy, needle) != NULL) {
			return copy;
		}
		free(copy);
		line += length + (end != NULL ? 1 : 0);
	}
	return NULL;
}

static bool line_ends_with(const char* text, const char* needle, const char* suffix) {
	char* line = line_with(text, needle);
	bool yes = false;
	if (line != NULL) {
		size_t n = strlen(line), m = strlen(suffix);
		yes = n >= m && strcmp(line + n - m, suffix) == 0;
		free(line);
	}
	return yes;
}

// A message of 30 bool keys whose description, "{name:bool,...}", is exactly `total` characters long.
static xpc_object_t message_with_description_length(int total, char tag) {
	int sum = total - 181; // 2 braces, 29 commas, 30 times ":bool"
	xpc_object_t message = xpc_dictionary_create(NULL, NULL, 0);
	for (int i = 0; i < 30; ++i) {
		int length = sum / 30 + (i < sum % 30 ? 1 : 0);
		char name[64];
		memset(name, 'x', sizeof(name));
		snprintf(name, sizeof(name), "Q%c%02d", tag, i);
		name[4] = 'x';
		name[length] = '\0';
		xpc_dictionary_set_bool(message, name, true);
	}
	return message;
}

// The client half, run in a child process: the daemon writes its table of counts when the connection ends, and a cancelled
// connection is only seen as ended once the client process exits.
static int run_client(bool log_mode) {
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

	if (log_mode) {
		// a selector that is not a string
		xpc_object_t wrong = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_uint64(wrong, "bsxpc_SEL", 7);
		expect_empty_reply(connection, wrong, "wrong-type selector");

		// key names with control and high bytes, and one that tries to forge a log line
		xpc_object_t raw = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_bool(raw, "darlingTestRaw\x01\x1b\xff\xc3\xa9", true);
		xpc_dictionary_set_bool(raw, "darlingTestForge\nFORGED-LINE-9z", true);
		expect_empty_reply(connection, raw, "raw-bytes");

		// more keys than the logger describes
		xpc_object_t many = xpc_dictionary_create(NULL, NULL, 0);
		for (int i = 0; i < 40; ++i) {
			char name[32];
			snprintf(name, sizeof(name), "darlingTestK%02d", i);
			xpc_dictionary_set_bool(many, name, true);
		}
		expect_empty_reply(connection, many, "many-keys");

		// key names around the length cap (48)
		xpc_object_t lengths = xpc_dictionary_create(NULL, NULL, 0);
		char p47[48], q48[49], r49[50];
		memset(p47, 'p', 47); p47[47] = '\0';
		memset(q48, 'q', 48); q48[48] = '\0';
		memset(r49, 'r', 49); r49[49] = '\0';
		xpc_dictionary_set_bool(lengths, p47, true);
		xpc_dictionary_set_bool(lengths, q48, true);
		xpc_dictionary_set_bool(lengths, r49, true);
		expect_empty_reply(connection, lengths, "name-length");

		// descriptions around the buffer limit (1536)
		expect_empty_reply(connection, message_with_description_length(1535, '5'), "description-1535");
		expect_empty_reply(connection, message_with_description_length(1536, '6'), "description-1536");
		expect_empty_reply(connection, message_with_description_length(1537, '7'), "description-1537");

		// a hostile selector: newline, escape, high bytes, then longer than the 96 characters the log keeps
		char hostile[200];
		memset(hostile, 'a', sizeof(hostile));
		memcpy(hostile, "darlingTestHostile\nFORGED-SEL-9z\x1b[31m\xff\xc3\xa9", 40);
		hostile[160] = '\0';
		xpc_object_t hostile_message = xpc_dictionary_create(NULL, NULL, 0);
		xpc_dictionary_set_string(hostile_message, "bsxpc_SEL", hostile);
		expect_empty_reply(connection, hostile_message, "hostile-selector");

		// more kinds than the table keeps, last because it fills the table
		for (int i = 0; i < 70; ++i) {
			xpc_object_t cap = xpc_dictionary_create(NULL, NULL, 0);
			char name[32];
			snprintf(name, sizeof(name), "darlingTestCap%02d", i);
			xpc_dictionary_set_bool(cap, name, true);
			expect_empty_reply(connection, cap, "kind-cap");
		}
	}

	xpc_connection_cancel(connection);
	return failures == 0 ? 0 : 1;
}

// A second client, after the first has gone: one message that the daemon already knows as a kind.
static int run_second_client(void) {
	failures = 0;
	uint8_t type = 0xAA;
	xpc_endpoint_t endpoint = xpc_endpoint_create_bs_named(SERVICE, 0, &type);
	if (endpoint == NULL) {
		fprintf(stderr, "FAIL: no endpoint for the second client\n");
		return 1;
	}
	xpc_connection_t connection = xpc_connection_create_from_endpoint(endpoint);
	xpc_connection_set_event_handler(connection, ^(xpc_object_t event) { (void)event; });
	xpc_connection_resume(connection);
	xpc_object_t message = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(message, "bsxpc", SENTINEL);
	expect_empty_reply(connection, message, "second-client");
	xpc_connection_cancel(connection);
	return failures == 0 ? 0 : 1;
}

int main(int argc, char** argv) {
	bool log_mode = !(argc > 1 && strcmp(argv[1], "default") == 0);
	pid_t client = fork();
	if (client < 0) {
		fprintf(stderr, "FAIL: fork failed\n");
		return 1;
	}
	if (client == 0) {
		_exit(run_client(log_mode));
	}
	int status = 0;
	waitpid(client, &status, 0);
	CHECK(WIFEXITED(status) && WEXITSTATUS(status) == 0, "the client half failed (see above)");

	if (!log_mode) {
		usleep(500000);
		CHECK(access(LOG_PATH, F_OK) != 0, "default mode created " LOG_PATH ": the log file must be opt-in (DARLING_SYSTEMAPPSERVICESD_LOG=1)");
		if (failures == 0) {
			puts("PASS: in default mode systemappservicesd answers with empty replies and creates no log file");
			return 0;
		}
		return 1;
	}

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
		fprintf(stderr, "FAIL: %s cannot be read: the daemon did not log (was the guest started with DARLING_SYSTEMAPPSERVICESD_LOG=1?)\n", LOG_PATH);
		return 1;
	}

	CHECK(count_lines(log, "keys={bsxpc:string}", "reply expected") >= 1, "no log line for the first kind (exactly the key bsxpc:string)");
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

	// the guards
	CHECK(count_lines(log, "bsxpc_SEL:uint64", "selector=(a uint64, not a string)") == 1, "a selector that is not a string is not logged as such");
	bool printable = true;
	for (const unsigned char* c = (const unsigned char*)log; *c != '\0'; ++c) {
		if (*c != '\n' && (*c < 0x20 || *c > 0x7e)) {
			printable = false;
		}
	}
	CHECK(printable, "the log holds a control or high byte from a key name");
	CHECK(count_lines(log, "darlingTestRaw?????:bool", NULL) == 1, "key names with control and high bytes are not logged with each byte replaced");
	CHECK(strstr(log, "\nFORGED-LINE-9z") == NULL && strncmp(log, "FORGED-LINE-9z", 14) != 0, "a newline in a key name forged a log line");
	CHECK(count_lines(log, "darlingTestK", ",+8 more}") == 1, "a dictionary of 40 keys is not logged as 32 keys and \"+8 more\"");
	char expect47[64], expect48[64], expect49[64];
	memset(expect47, 'p', 47); strcpy(expect47 + 47, ":bool");
	memset(expect48, 'q', 48); strcpy(expect48 + 48, ":bool");
	memset(expect49, 'r', 47); strcpy(expect49 + 47, "~:bool");
	CHECK(count_lines(log, expect47, NULL) == 1, "a key name of 47 characters is not logged whole");
	CHECK(count_lines(log, expect48, NULL) == 1, "a key name of 48 characters is not logged whole");
	CHECK(count_lines(log, expect49, NULL) == 1, "a key name of 49 characters is not cut to 47 plus a tilde");
	CHECK(line_ends_with(log, "keys={Q500x", "}"), "a description of 1535 characters is not logged whole");
	CHECK(line_ends_with(log, "keys={Q600x", "..."), "a description of 1536 characters is not marked as cut");
	CHECK(line_ends_with(log, "keys={Q700x", "..."), "a description of 1537 characters is not marked as cut");
	CHECK(count_lines(log, "more than 64 kinds", NULL) == 1, "the full table is not reported exactly once");
	CHECK(count_lines(log, " kind 65", NULL) == 0, "the table grew past 64 kinds");

	// the hostile selector: cleaned, cut to 96 characters with a tilde, no forged line
	char hostile_expected[160];
	snprintf(hostile_expected, sizeof(hostile_expected), "selector=darlingTestHostile?FORGED-SEL-9z??31m???");
	size_t have = strlen(hostile_expected) - strlen("selector=");
	memset(hostile_expected + strlen(hostile_expected), 'a', 95 - have);
	strcpy(hostile_expected + strlen(hostile_expected), "~ (unknown");
	CHECK(count_lines(log, hostile_expected, NULL) == 1, "a hostile selector is not logged cleaned and cut to 96 characters");
	CHECK(strstr(log, "\nFORGED-SEL-9z") == NULL, "a newline in a selector forged a log line");

	// the daemon must survive the first client's disconnect: a second client finds it with its table intact
	pid_t second = fork();
	if (second == 0) {
		_exit(run_second_client());
	}
	int second_status = 0;
	waitpid(second, &second_status, 0);
	CHECK(WIFEXITED(second_status) && WEXITSTATUS(second_status) == 0, "the second client failed (see above)");
	char second_kind[64];
	snprintf(second_kind, sizeof(second_kind), "kind 1, pid %ld:", (long)second);
	char* log2 = read_log();
	CHECK(log2 != NULL && strstr(log2, second_kind) == NULL, "the daemon forgot its table after the first client left: it crashed and was restarted");
	free(log2);

	if (failures == 0) {
		puts("PASS: systemappservicesd answers with empty replies, logs key names, types and selector once per kind, and holds every guard");
		return 0;
	}
	return 1;
}
