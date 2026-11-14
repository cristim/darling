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

// Stand-in for the process-lifecycle service that apps look up as "com.apple.runningboard".
//
// Darling has no process-lifecycle management (no suspension, no jetsam-style policy), so the service has nothing
// to grant or enforce. It owns the Mach service name so the launchd lookup succeeds, accepts connections and
// answers every request with an explicit reply instead of leaving the client waiting.
//
// Clean-room status of the protocol: NOTHING about the wire protocol (message keys, types, reply shapes) comes from
// a permitted source. The service name was observed Darling-side (a failing launchd lookup). Every reply below is a
// GUESS, chosen by observing how the client behaves, and is marked as such. Do not read it as the real protocol.
//
// Darling-side logging: with DARLING_RUNNINGBOARDD_LOG=1 in the environment the service logs, per message, the key
// names (nested dictionaries included), the XPC type names and array element counts of what it received (never the values, never raw bytes) to
// /var/log/runningboardd.log. This is how the daemon itself informs the next step of development.
//
// Reply table (development aid, default off): DARLING_RUNNINGBOARDD_REPLY_TABLE=<path to a JSON file> replaces the reply
// for the operation names the file lists (format: replytable.h). The file is read once at start and a malformed file
// stops the daemon with a logged error. Operations the file does not list keep the default reply below. The format
// encodes no protocol knowledge: what a committed table contains has to come from a documented source.
//
// Reply mode (GUESS, development switch): DARLING_RUNNINGBOARDD_REPLY selects what a request that expects a reply
// gets: "error" (default: a dictionary carrying a human-readable error string), "empty" (an empty dictionary), or
// "cancel" (cancel the connection), or "ignore" (never answer). Unknown values are rejected at startup, loudly.

#include <dispatch/dispatch.h>
#include <xpc/xpc.h>
#include <xpc/connection.h>

#include "handshake.h"
#include "replytable.h"

#include <stdarg.h>
#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>

#define SERVICE_NAME "com.apple.runningboard"
#define LOG_PATH "/var/log/runningboardd.log"
#define LOG_ENV "DARLING_RUNNINGBOARDD_LOG"
#define REPLY_ENV "DARLING_RUNNINGBOARDD_REPLY"
#define REPLY_TABLE_ENV "DARLING_RUNNINGBOARDD_REPLY_TABLE"
#define DELAY_ENV "DARLING_RUNNINGBOARDD_REPLY_DELAY_MS"
#define DECODE_ENV "DARLING_RUNNINGBOARDD_LOG_DECODE"

// GUESS: the key name of the error reply. Chosen by us; no source says what a client reads.
// key name observed Darling-side (key names only were logged before this)
#define SELECTOR_KEY "rbs_selector"
#define ERROR_REPLY_KEY "darling-error"

typedef enum {
	reply_mode_error,
	reply_mode_empty,
	reply_mode_cancel,
	reply_mode_ignore,
} reply_mode_t;

#define UNIMPLEMENTED_LOG_LIMIT 16

static bool verbose = false;
static const char* decode_selector = NULL;
static int reply_delay_ms = 0;
static unsigned unimplemented_logged = 0;
static rt_table_t* reply_table = NULL;
static reply_mode_t reply_mode = reply_mode_error;

// one fprintf call per line so concurrent connection handlers do not interleave
static void rb_log(const char* format, ...) __attribute__((format(printf, 1, 2)));
static void rb_log(const char* format, ...) {
	char line[4096];
	va_list args;
	va_start(args, format);
	vsnprintf(line, sizeof(line), format, args);
	va_end(args);
	struct timeval now;
	gettimeofday(&now, NULL);
	fprintf(stderr, "%lld.%03d runningboardd: %s\n", (long long)now.tv_sec, (int)(now.tv_usec / 1000), line);
	fflush(stderr);
}

static const char* type_name(xpc_object_t object) {
	xpc_type_t type = xpc_get_type(object);
	if (type == XPC_TYPE_DICTIONARY) return "dictionary";
	if (type == XPC_TYPE_ARRAY) return "array";
	if (type == XPC_TYPE_STRING) return "string";
	if (type == XPC_TYPE_INT64) return "int64";
	if (type == XPC_TYPE_UINT64) return "uint64";
	if (type == XPC_TYPE_DOUBLE) return "double";
	if (type == XPC_TYPE_BOOL) return "bool";
	if (type == XPC_TYPE_DATA) return "data";
	if (type == XPC_TYPE_DATE) return "date";
	if (type == XPC_TYPE_UUID) return "uuid";
	if (type == XPC_TYPE_FD) return "fd";
	if (type == XPC_TYPE_NULL) return "null";
	if (type == XPC_TYPE_ENDPOINT) return "endpoint";
	if (type == XPC_TYPE_CONNECTION) return "connection";
	if (type == XPC_TYPE_ERROR) return "error";
	if (type == XPC_TYPE_SHMEM) return "shmem";
	return "other";
}

typedef struct {
	char text[4096];
	size_t used;
} shape_t;

static void shape_append(shape_t* shape, const char* format, ...) __attribute__((format(printf, 2, 3)));
static void shape_append(shape_t* shape, const char* format, ...) {
	va_list args;
	if (shape->used >= sizeof(shape->text) - 1) {
		return;
	}
	va_start(args, format);
	int written = vsnprintf(shape->text + shape->used, sizeof(shape->text) - shape->used, format, args);
	va_end(args);
	if (written > 0) {
		size_t room = sizeof(shape->text) - shape->used - 1;
		shape->used += (size_t)written < room ? (size_t)written : room;
	}
}

#define SHAPE_MAX_DEPTH 4

// Appends "type" for a value; for a dictionary also the nested "{key:type ...}", for an array its element count.
// Key names are peer-controlled, so they are length-capped and unprintable bytes become '?'. Values are never read.
static void shape_describe(shape_t* shape, xpc_object_t value, unsigned depth) {
	shape_append(shape, "%s", type_name(value));
	xpc_type_t type = xpc_get_type(value);
	if (type == XPC_TYPE_ARRAY) {
		shape_append(shape, "[%zu]", xpc_array_get_count(value));
	} else if (type == XPC_TYPE_DICTIONARY && depth < SHAPE_MAX_DEPTH) {
		shape_append(shape, "{");
		xpc_dictionary_apply(value, ^bool(const char* key, xpc_object_t child) {
			char clean[65];
			size_t i = 0;
			for (; key[i] != '\0' && i < sizeof(clean) - 1; ++i) {
				clean[i] = (key[i] >= 0x20 && key[i] < 0x7f) ? key[i] : '?';
			}
			clean[i] = '\0';
			shape_append(shape, " %s:", clean);
			shape_describe(shape, child, depth + 1);
			return true;
		});
		shape_append(shape, " }");
	}
}

static void log_message_shape(xpc_connection_t connection, xpc_object_t message) {
	shape_t shape = { .used = 0 };
	shape.text[0] = '\0';
	shape_describe(&shape, message, 0);
	rb_log("message from pid %d: %s", (int)xpc_connection_get_pid(connection), shape.text);
}

// The one value the daemon logs: the operation name a client asks for in "rbs_selector" (comparable to a selector name
// in an exception message), only with DARLING_RUNNINGBOARDD_LOG=1, length-capped, restricted to identifier characters
// (':' included, as in Objective-C selectors). Arguments are never logged.
static void log_selector(xpc_connection_t connection, xpc_object_t message) {
	const char* selector = xpc_dictionary_get_string(message, SELECTOR_KEY);
	char clean[97];
	size_t i = 0;
	if (selector == NULL) {
		return;
	}
	for (; selector[i] != '\0' && i < sizeof(clean) - 1; ++i) {
		char c = selector[i];
		clean[i] = (isalnum((unsigned char)c) || c == '_' || c == ':' || c == '.' || c == '$') ? c : '?';
	}
	clean[i] = '\0';
	rb_log("pid %d: selector %s", (int)xpc_connection_get_pid(connection), clean);
}

static xpc_object_t node_to_xpc(const rt_node_t* node) {
	switch (node->type) {
		case rt_null: return xpc_null_create();
		case rt_bool: return xpc_bool_create(node->boolean);
		case rt_int64: return xpc_int64_create(node->i64);
		case rt_uint64: return xpc_uint64_create(node->u64);
		case rt_string: return xpc_string_create((const char*)node->bytes);
		case rt_data: return xpc_data_create(node->bytes, node->bytes_length);
		case rt_array: {
			xpc_object_t array = xpc_array_create(NULL, 0);
			for (size_t i = 0; i < node->count; ++i) {
				xpc_object_t item = node_to_xpc(node->items[i]);
				xpc_array_append_value(array, item);
				xpc_release(item);
			}
			return array;
		}
		case rt_dictionary: {
			xpc_object_t dictionary = xpc_dictionary_create(NULL, NULL, 0);
			for (size_t i = 0; i < node->count; ++i) {
				xpc_object_t item = node_to_xpc(node->items[i]);
				xpc_dictionary_set_value(dictionary, node->keys[i], item);
				xpc_release(item);
			}
			return dictionary;
		}
	}
	return xpc_null_create();
}

static bool is_handshake(xpc_object_t message) {
	const char* selector = xpc_dictionary_get_string(message, SELECTOR_KEY);
	return selector != NULL && strcmp(selector, HANDSHAKE_SELECTOR) == 0;
}

static const rt_node_t* table_entry(xpc_object_t message) {
	const char* selector = xpc_dictionary_get_string(message, SELECTOR_KEY);
	return (reply_table != NULL && selector != NULL) ? rt_lookup(reply_table, selector) : NULL;
}

// Fills the reply from the reply table when it has an entry for the request's operation name.
static bool fill_reply_from_table(xpc_object_t reply, xpc_object_t message) {
	const rt_node_t* entry = table_entry(message);
	if (entry == NULL) {
		return false;
	}
	for (size_t i = 0; i < entry->count; ++i) {
		xpc_object_t value = node_to_xpc(entry->items[i]);
		xpc_dictionary_set_value(reply, entry->keys[i], value);
		xpc_release(value);
	}
	return true;
}

static void set_value_and_release(xpc_object_t dictionary, const char* key, xpc_object_t value) {
	xpc_dictionary_set_value(dictionary, key, value);
	xpc_release(value);
}

// Development aid for deciding a reply (DARLING_RUNNINGBOARDD_LOG_DECODE=<selector>): logs the decoded request of one
// operation with its scalar values. Strings are redacted here before they are written (digit runs of three or more become
// <num>, any word containing '/' becomes <path>, text capped at 120 characters), integers under a key that names a pid or
// uid become <id>, data is logged as its length only, and no address or raw byte ever appears.
static void decoded_append_string(shape_t* shape, const char* text) {
	char out[161];
	size_t used = 0;
	size_t i = 0;
	while (text[i] != '\0' && used < 120) {
		if (isdigit((unsigned char)text[i])) {
			size_t run = 0;
			while (isdigit((unsigned char)text[i + run])) ++run;
			if (run >= 3) {
				used += (size_t)snprintf(out + used, sizeof(out) - used, "<num>");
				i += run;
				continue;
			}
		}
		if (text[i] == '/') {
			used += (size_t)snprintf(out + used, sizeof(out) - used, "<path>");
			while (text[i] != '\0' && text[i] != ' ') ++i;
			continue;
		}
		out[used++] = (isprint((unsigned char)text[i]) ? text[i] : '?');
		++i;
	}
	out[used < sizeof(out) ? used : sizeof(out) - 1] = '\0';
	shape_append(shape, "\"%s\"%s", out, text[i] != '\0' ? "..." : "");
}

static void decoded_describe(shape_t* shape, const char* key, xpc_object_t value, unsigned depth) {
	xpc_type_t type = xpc_get_type(value);
	bool is_id = key != NULL && (strstr(key, "pid") != NULL || strstr(key, "uid") != NULL || strstr(key, "Pid") != NULL);
	if (type == XPC_TYPE_STRING) {
		decoded_append_string(shape, xpc_string_get_string_ptr(value));
	} else if (type == XPC_TYPE_INT64) {
		if (is_id) shape_append(shape, "int64<id>"); else shape_append(shape, "int64(%lld)", (long long)xpc_int64_get_value(value));
	} else if (type == XPC_TYPE_UINT64) {
		if (is_id) shape_append(shape, "uint64<id>"); else shape_append(shape, "uint64(%llu)", (unsigned long long)xpc_uint64_get_value(value));
	} else if (type == XPC_TYPE_BOOL) {
		shape_append(shape, "bool(%s)", xpc_bool_get_value(value) ? "true" : "false");
	} else if (type == XPC_TYPE_DOUBLE) {
		shape_append(shape, "double(%g)", xpc_double_get_value(value));
	} else if (type == XPC_TYPE_DATA) {
		shape_append(shape, "data[%zu bytes]", xpc_data_get_length(value));
	} else if (type == XPC_TYPE_ARRAY && depth < SHAPE_MAX_DEPTH + 2) {
		shape_append(shape, "[");
		size_t count = xpc_array_get_count(value);
		for (size_t i = 0; i < count; ++i) {
			shape_append(shape, " ");
			decoded_describe(shape, NULL, xpc_array_get_value(value, i), depth + 1);
		}
		shape_append(shape, " ]");
	} else if (type == XPC_TYPE_DICTIONARY && depth < SHAPE_MAX_DEPTH + 2) {
		shape_append(shape, "{");
		xpc_dictionary_apply(value, ^bool(const char* child_key, xpc_object_t child) {
			char clean[65];
			size_t i = 0;
			for (; child_key[i] != '\0' && i < sizeof(clean) - 1; ++i) {
				clean[i] = (child_key[i] >= 0x20 && child_key[i] < 0x7f) ? child_key[i] : '?';
			}
			clean[i] = '\0';
			shape_append(shape, " %s=", clean);
			decoded_describe(shape, clean, child, depth + 1);
			return true;
		});
		shape_append(shape, " }");
	} else {
		shape_append(shape, "%s", type_name(value));
	}
}

static void log_decoded_request(xpc_connection_t connection, xpc_object_t message) {
	shape_t shape = { .used = 0 };
	shape.text[0] = '\0';
	decoded_describe(&shape, NULL, message, 0);
	rb_log("pid %d: decoded request: %s", (int)xpc_connection_get_pid(connection), shape.text);
}

// Development aid (DARLING_RUNNINGBOARDD_REPLY_DELAY_MS): operations other than the handshake are answered after a delay,
// to tell a client that reacts to the reply apart from one that reacts to time.
static void send_reply(xpc_connection_t connection, xpc_object_t reply) {
	if (reply_delay_ms <= 0) {
		xpc_connection_send_message(connection, reply);
		xpc_release(reply);
		return;
	}
	xpc_retain(connection);
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)reply_delay_ms * NSEC_PER_MSEC), dispatch_get_global_queue(0, 0), ^{
		xpc_connection_send_message(connection, reply);
		xpc_release(reply);
		xpc_release(connection);
	});
}

static void reply_to(xpc_connection_t connection, xpc_object_t message) {
	xpc_object_t reply = xpc_dictionary_create_reply(message);
	if (reply == NULL) {
		// a send-only message: there is nobody waiting for an answer
		if (verbose) {
			rb_log("pid %d: message expects no reply", (int)xpc_connection_get_pid(connection));
		}
		return;
	}

	if (fill_reply_from_table(reply, message)) {
		if (verbose) {
			rb_log("pid %d: replied from the reply table", (int)xpc_connection_get_pid(connection));
		}
		send_reply(connection, reply);
		return;
	}

	// PROTOCOL.md "REAL-MAC REPLY": the reply to the handshake carries the response under the key "return-value"
	if (is_handshake(message)) {
		set_value_and_release(reply, "return-value", handshake_response_create(connection));
		xpc_connection_send_message(connection, reply);
		xpc_release(reply);
		return;
	}

	switch (reply_mode) {
		case reply_mode_error:
			// GUESS: shape of an error reply
			xpc_dictionary_set_string(reply, ERROR_REPLY_KEY, "runningboardd stand-in: request not implemented");
			break;
		case reply_mode_empty:
			// GUESS: an empty dictionary reads as success to some clients and as garbage to others
			break;
		case reply_mode_cancel:
			xpc_release(reply);
			xpc_connection_cancel(connection);
			return;
		case reply_mode_ignore:
			// never answered: the client's request stays outstanding (experiment: separates "reply failed" from "no reply")
			xpc_release(reply);
			return;
	}
	send_reply(connection, reply);
}

static void handle_peer_event(xpc_connection_t connection, xpc_object_t event) {
	xpc_type_t type = xpc_get_type(event);

	if (type == XPC_TYPE_DICTIONARY) {
		// an unimplemented request must not be silent, but a client that retries every second must not fill the disk:
		// the first few are always logged, the rest only with DARLING_RUNNINGBOARDD_LOG=1
		unsigned seen = (table_entry(event) != NULL || is_handshake(event)) ? UNIMPLEMENTED_LOG_LIMIT + 1 : __atomic_add_fetch(&unimplemented_logged, 1, __ATOMIC_RELAXED);
		if (seen <= UNIMPLEMENTED_LOG_LIMIT) {
			rb_log("pid %d: unimplemented request (set " LOG_ENV "=1 to log every request's keys)%s", (int)xpc_connection_get_pid(connection),
				seen == UNIMPLEMENTED_LOG_LIMIT ? "; further unimplemented requests are not logged without it" : "");
		}
		if (verbose) {
			log_message_shape(connection, event);
			log_selector(connection, event);
		}
		if (decode_selector != NULL) {
			const char* selector = xpc_dictionary_get_string(event, SELECTOR_KEY);
			if (selector != NULL && strcmp(selector, decode_selector) == 0) {
				log_decoded_request(connection, event);
			}
		}
		reply_to(connection, event);
	} else if (type == XPC_TYPE_ERROR) {
		if (verbose) {
			const char* description = xpc_dictionary_get_string(event, XPC_ERROR_KEY_DESCRIPTION);
			rb_log("connection event from pid %d: %s", (int)xpc_connection_get_pid(connection), description ? description : "error");
		}
	} else {
		rb_log("pid %d: unexpected %s event, ignored", (int)xpc_connection_get_pid(connection), type_name(event));
	}
}

static void handle_new_connection(xpc_connection_t connection, dispatch_queue_t queue) {
	if (verbose) {
		rb_log("new connection from pid %d euid %d", (int)xpc_connection_get_pid(connection), (int)xpc_connection_get_euid(connection));
	}
	xpc_connection_set_target_queue(connection, queue);
	xpc_connection_set_event_handler(connection, ^(xpc_object_t event) {
		handle_peer_event(connection, event);
	});
	xpc_connection_resume(connection);
}

static bool load_reply_table(const char* path) {
	char error[256];
	FILE* file = fopen(path, "rb");
	if (file == NULL) {
		rb_log("cannot open the reply table '%s'", path);
		return false;
	}
	char* text = malloc(1024 * 1024 + 2);
	size_t length = text ? fread(text, 1, 1024 * 1024 + 1, file) : 0;
	bool read_ok = text != NULL && !ferror(file);
	fclose(file);
	if (!read_ok) {
		rb_log("cannot read the reply table '%s'", path);
		free(text);
		return false;
	}
	reply_table = rt_parse(text, length, error, sizeof(error));
	free(text);
	if (reply_table == NULL) {
		rb_log("invalid reply table '%s': %s", path, error);
		return false;
	}
	rb_log("reply table '%s' loaded: %zu operation(s)", path, rt_selector_count(reply_table));
	return true;
}

int main(void) {
	const char* mode = getenv(REPLY_ENV);
	verbose = getenv(LOG_ENV) != NULL && strcmp(getenv(LOG_ENV), "0") != 0;

	// launchd's stdout/stderr redirection is unreliable in the prefix, so own the log file (as the libxpc test service does)
	freopen(LOG_PATH, "a", stderr);

	if (mode != NULL) {
		if (strcmp(mode, "error") == 0) reply_mode = reply_mode_error;
		else if (strcmp(mode, "empty") == 0) reply_mode = reply_mode_empty;
		else if (strcmp(mode, "cancel") == 0) reply_mode = reply_mode_cancel;
		else if (strcmp(mode, "ignore") == 0) reply_mode = reply_mode_ignore;
		else {
			rb_log("unknown " REPLY_ENV " value '%s' (expected error, empty, cancel or ignore)", mode);
			return 1;
		}
	}

	if (getenv(DELAY_ENV) != NULL) {
		reply_delay_ms = atoi(getenv(DELAY_ENV));
	}
	decode_selector = getenv(DECODE_ENV);
	if (decode_selector != NULL && decode_selector[0] == '\0') {
		decode_selector = NULL;
	}

	const char* table_path = getenv(REPLY_TABLE_ENV);
	if (table_path != NULL && table_path[0] != '\0') {
		if (!load_reply_table(table_path)) {
			return 1;
		}
	}

	dispatch_queue_t queue = dispatch_queue_create("org.darlinghq.runningboardd.connections", DISPATCH_QUEUE_CONCURRENT);
	xpc_connection_t server = xpc_connection_create_mach_service(SERVICE_NAME, queue, XPC_CONNECTION_MACH_SERVICE_LISTENER);
	if (server == NULL) {
		rb_log("could not create the listener for " SERVICE_NAME);
		return 1;
	}

	xpc_connection_set_event_handler(server, ^(xpc_object_t event) {
		if (xpc_get_type(event) == XPC_TYPE_CONNECTION) {
			handle_new_connection(event, queue);
		} else if (event == XPC_ERROR_CONNECTION_INVALID) {
			// the service name is gone (e.g. launchd shutting down); nothing left to serve
			rb_log("listener invalidated, exiting");
			exit(0);
		} else {
			rb_log("unexpected %s event on the listener, ignored", type_name(event));
		}
	});
	xpc_connection_resume(server);
	if (verbose) {
		rb_log("serving " SERVICE_NAME " (reply mode %s)", mode ? mode : "error");
	}

	dispatch_main();
}
