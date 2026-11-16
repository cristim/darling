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

// What the clients of com.apple.frontboard.systemappservices send is not documented anywhere we may read, so the daemon
// is the instrument that learns it: every message is described by key names and value types. Values are never logged,
// because they can carry user data. The one exception is the string under SELECTOR_KEY, which names the operation being
// called (an identifier, not user data); it is cleaned to identifier characters and capped.

#include "messages.h"

#include <ctype.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>

#define SELECTOR_KEY "bsxpc_SEL"
#define MAX_KINDS 64
#define MAX_SHAPE 1536
#define MAX_NAME 48
#define MAX_SELECTOR 96
#define MAX_KEYS 32
#define MAX_DEPTH 4

typedef struct {
	char* shape;
	char selector[MAX_SELECTOR + 1];
	bool has_selector;
	bool reply_expected;
	unsigned long count;
	unsigned long dumped;
} kind_t;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static kind_t kinds[MAX_KINDS];
static unsigned kind_count = 0;
static bool dirty = false;
static bool table_full_logged = false;

void messages_log(const char* format, ...) {
	char line[2560];
	va_list args;
	va_start(args, format);
	vsnprintf(line, sizeof(line), format, args);
	va_end(args);
	struct timeval now;
	gettimeofday(&now, NULL);
	// one fprintf per line so concurrent connection handlers do not interleave
	fprintf(stderr, "%lld.%03d systemappservicesd: %s\n", (long long)now.tv_sec, (int)(now.tv_usec / 1000), line);
	fflush(stderr);
}

static char* checked_strdup(const char* s) {
	char* copy = strdup(s);
	if (copy == NULL) {
		messages_log("out of memory while describing a message, aborting");
		abort();
	}
	return copy;
}

typedef struct {
	char* data;
	size_t size;
	size_t used;
	bool truncated;
} text_t;

static void text_add(text_t* text, const char* s) {
	size_t n = strlen(s);
	if (text->used + n >= text->size) {
		n = text->size - 1 - text->used;
		text->truncated = true;
	}
	memcpy(text->data + text->used, s, n);
	text->used += n;
	text->data[text->used] = '\0';
}

// Key names and selectors come from the peer: keep identifier characters only, and cap the length.
static void clean_name(const char* name, size_t limit, char* out) {
	size_t i = 0;
	for (; name[i] != '\0' && i < limit; ++i) {
		char c = name[i];
		out[i] = (isalnum((unsigned char)c) || c == '_' || c == ':' || c == '.' || c == '$' || c == '-') ? c : '?';
	}
	if (name[i] != '\0') {
		out[i - 1] = '~';
	}
	out[i] = '\0';
}

// The public XPC type constants; the type's own name is not in the public headers.
static const char* type_name(xpc_object_t value) {
	xpc_type_t type = xpc_get_type(value);
	static const struct { xpc_type_t type; const char* name; } known[] = {
		{ XPC_TYPE_CONNECTION, "connection" }, { XPC_TYPE_ENDPOINT, "endpoint" }, { XPC_TYPE_NULL, "null" },
		{ XPC_TYPE_BOOL, "bool" }, { XPC_TYPE_INT64, "int64" }, { XPC_TYPE_UINT64, "uint64" }, { XPC_TYPE_DOUBLE, "double" },
		{ XPC_TYPE_DATE, "date" }, { XPC_TYPE_DATA, "data" }, { XPC_TYPE_STRING, "string" }, { XPC_TYPE_UUID, "uuid" },
		{ XPC_TYPE_FD, "fd" }, { XPC_TYPE_SHMEM, "shmem" }, { XPC_TYPE_ARRAY, "array" }, { XPC_TYPE_DICTIONARY, "dictionary" },
		{ XPC_TYPE_ERROR, "error" },
	};
	for (size_t i = 0; i < sizeof(known) / sizeof(known[0]); ++i) {
		if (known[i].type == type) {
			return known[i].name;
		}
	}
	return "unknown-type";
}

static int compare_names(const void* a, const void* b) {
	return strcmp(*(char* const*)a, *(char* const*)b);
}

static void describe(xpc_object_t value, text_t* text, int depth);

static void describe_dictionary(xpc_object_t dictionary, text_t* text, int depth) {
	// dictionary order is not stable between runs; sorted names make the same kind produce the same description
	char* names[MAX_KEYS];
	__block char** names_block = names;
	__block unsigned seen = 0;
	xpc_dictionary_apply(dictionary, ^bool(const char* key, xpc_object_t child) {
		(void)child;
		if (seen < MAX_KEYS) {
			names_block[seen] = checked_strdup(key);
		}
		++seen;
		return true;
	});
	unsigned shown = seen < MAX_KEYS ? seen : MAX_KEYS;
	qsort(names, shown, sizeof(names[0]), compare_names);

	text_add(text, "{");
	for (unsigned i = 0; i < shown; ++i) {
		char clean[MAX_NAME + 1];
		clean_name(names[i], MAX_NAME, clean);
		if (i > 0) {
			text_add(text, ",");
		}
		text_add(text, clean);
		text_add(text, ":");
		xpc_object_t child = xpc_dictionary_get_value(dictionary, names[i]);
		if (child != NULL) {
			describe(child, text, depth + 1);
		}
		free(names[i]);
	}
	if (seen > shown) {
		char more[32];
		snprintf(more, sizeof(more), ",+%u more", seen - shown);
		text_add(text, more);
	}
	text_add(text, "}");
}

static void describe_array(xpc_object_t array, text_t* text) {
	size_t count = xpc_array_get_count(array);
	char head[48];
	snprintf(head, sizeof(head), "array[%zu]", count);
	text_add(text, head);
	if (count == 0) {
		return;
	}
	const char* first = type_name(xpc_array_get_value(array, 0));
	bool mixed = false;
	for (size_t i = 1; i < count && i < 64; ++i) {
		if (strcmp(type_name(xpc_array_get_value(array, i)), first) != 0) {
			mixed = true;
		}
	}
	text_add(text, mixed ? " of mixed" : " of ");
	if (!mixed) {
		text_add(text, first);
	}
}

static void describe(xpc_object_t value, text_t* text, int depth) {
	xpc_type_t type = xpc_get_type(value);
	if (type == XPC_TYPE_DICTIONARY) {
		if (depth >= MAX_DEPTH) {
			text_add(text, "dictionary{...}");
		} else {
			describe_dictionary(value, text, depth);
		}
	} else if (type == XPC_TYPE_ARRAY) {
		describe_array(value, text);
	} else {
		text_add(text, type_name(value));
	}
}

void messages_record(xpc_connection_t peer, xpc_object_t message, bool reply_expected) {
	char shape_buffer[MAX_SHAPE];
	text_t shape = { shape_buffer, sizeof(shape_buffer), 0, false };
	shape_buffer[0] = '\0';
	describe(message, &shape, 0);
	if (shape.truncated) {
		shape_buffer[sizeof(shape_buffer) - 4] = '\0';
		strcat(shape_buffer, "...");
	}

	char selector[MAX_SELECTOR + 1] = "";
	bool has_selector = false;
	xpc_object_t selector_value = xpc_dictionary_get_value(message, SELECTOR_KEY);
	if (selector_value != NULL) {
		has_selector = true;
		if (xpc_get_type(selector_value) == XPC_TYPE_STRING) {
			clean_name(xpc_string_get_string_ptr(selector_value), MAX_SELECTOR, selector);
		} else {
			snprintf(selector, sizeof(selector), "(a %s, not a string)", type_name(selector_value));
		}
	}

	pthread_mutex_lock(&lock);
	dirty = true;
	kind_t* kind = NULL;
	for (unsigned i = 0; i < kind_count; ++i) {
		if (kinds[i].reply_expected == reply_expected && kinds[i].has_selector == has_selector &&
			strcmp(kinds[i].selector, selector) == 0 && strcmp(kinds[i].shape, shape_buffer) == 0) {
			kind = &kinds[i];
			break;
		}
	}
	if (kind != NULL) {
		++kind->count;
		pthread_mutex_unlock(&lock);
		return;
	}
	if (kind_count == MAX_KINDS) {
		bool say = !table_full_logged;
		table_full_logged = true;
		pthread_mutex_unlock(&lock);
		if (say) {
			messages_log("more than %d kinds of message seen; new kinds are no longer listed", MAX_KINDS);
		}
		return;
	}
	kind = &kinds[kind_count++];
	kind->shape = checked_strdup(shape_buffer);
	snprintf(kind->selector, sizeof(kind->selector), "%s", selector);
	kind->has_selector = has_selector;
	kind->reply_expected = reply_expected;
	kind->count = 1;
	unsigned number = kind_count;
	pthread_mutex_unlock(&lock);

	// the daemon implements no operation, so every selector it is called with is unknown to it
	char selector_text[MAX_SELECTOR + 64];
	if (has_selector) {
		snprintf(selector_text, sizeof(selector_text), " selector=%s (unknown: no operation is implemented)", selector);
	} else {
		selector_text[0] = '\0';
	}
	messages_log("kind %u, pid %d: reply %s%s keys=%s", number, (int)xpc_connection_get_pid(peer),
		reply_expected ? "expected, answered with an empty dictionary (GUESS: not in the public documentation, reply shape unknown)" : "not expected",
		selector_text, shape_buffer);
}

void messages_log_table(void) {
	pthread_mutex_lock(&lock);
	if (!dirty) {
		pthread_mutex_unlock(&lock);
		return;
	}
	dirty = false;
	// only kinds whose count changed since the last table: a table is at most MAX_KINDS lines and quiet connections add none
	for (unsigned i = 0; i < kind_count; ++i) {
		kind_t* kind = &kinds[i];
		if (kind->count == kind->dumped) {
			continue;
		}
		kind->dumped = kind->count;
		messages_log("table: kind %u seen %lu times, reply %s%s%s", i + 1, kind->count, kind->reply_expected ? "expected" : "not expected",
			kind->has_selector ? ", selector " : "", kind->has_selector ? kind->selector : "");
	}
	pthread_mutex_unlock(&lock);
}
