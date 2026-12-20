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

// Reply table: a JSON file that maps an operation name (the rbs_selector value) to the reply the daemon sends for it.
// The file format only describes typed values; it encodes no knowledge of any real protocol.
//
//   { "<selector>": { "t": "dictionary", "v": { "<key>": <typed value>, ... } }, ... }
//
// A typed value is { "t": <type>, "v": <value> } with t one of: string (v a JSON string), int64 and uint64 (v a JSON
// integer in range), bool (v true or false), data (v a string of hex digits), array (v a JSON array of typed values),
// dictionary (v a JSON object of typed values), null (no v). The reply for a selector is the dictionary's entries.
// Anything malformed is an error with a message; nothing is silently skipped.
//
// This unit has no XPC dependency so that its parser can be tested on the host.

#ifndef RUNNINGBOARDD_REPLYTABLE_H
#define RUNNINGBOARDD_REPLYTABLE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

typedef enum {
	rt_null,
	rt_bool,
	rt_int64,
	rt_uint64,
	rt_string,
	rt_data,
	rt_array,
	rt_dictionary,
} rt_type_t;

typedef struct rt_node {
	rt_type_t type;
	bool boolean;
	int64_t i64;
	uint64_t u64;
	// string: NUL-terminated text; data: raw bytes. bytes_length excludes the terminator.
	unsigned char* bytes;
	size_t bytes_length;
	// array: items only; dictionary: keys and items
	char** keys;
	struct rt_node** items;
	size_t count;
} rt_node_t;

typedef struct rt_table rt_table_t;

// Returns NULL and fills error on failure.
rt_table_t* rt_parse(const char* text, size_t length, char* error, size_t error_size);

// The reply dictionary for a selector, or NULL when the table has no entry for it.
const rt_node_t* rt_lookup(const rt_table_t* table, const char* selector);

size_t rt_selector_count(const rt_table_t* table);

void rt_free(rt_table_t* table);

#endif
