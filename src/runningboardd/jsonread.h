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

// A small strict JSON reader (objects, arrays, strings, number literals, true/false/null) used by the reply table. Numbers
// are kept as their literal text so the caller decides the integer type and range. No XPC dependency (host-testable).

#ifndef RUNNINGBOARDD_JSONREAD_H
#define RUNNINGBOARDD_JSONREAD_H

#include <stdbool.h>
#include <stddef.h>

typedef enum { jv_null, jv_bool, jv_number, jv_string, jv_array, jv_object } jv_type_t;

typedef struct jv {
	jv_type_t type;
	bool boolean;
	char* text; // number: the literal; string: the decoded text (text_length excludes the terminator)
	size_t text_length;
	char** keys; // object only
	struct jv** items;
	size_t count;
} jv_t;

// Whole-input parse: trailing text, duplicate object keys, nesting deeper than 16 and input over 1 MiB are errors.
// Returns NULL and fills error on failure.
jv_t* json_parse(const char* text, size_t length, char* error, size_t error_size);

void jv_free(jv_t* value);

// The member of an object by key, or NULL.
const jv_t* jv_member(const jv_t* object, const char* key);

// 0-15 for a hex digit, -1 otherwise.
int json_hex_value(int c);

#endif
