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

// See jsonread.h.

#include "jsonread.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_DEPTH 16
#define MAX_TEXT (1024 * 1024)

typedef struct {
	const char* p;
	const char* end;
	char* error;
	size_t error_size;
	bool failed;
} reader_t;

static void fail(reader_t* r, const char* format, ...) __attribute__((format(printf, 2, 3)));
static void fail(reader_t* r, const char* format, ...) {
	if (r->failed) {
		return;
	}
	r->failed = true;
	va_list args;
	va_start(args, format);
	vsnprintf(r->error, r->error_size, format, args);
	va_end(args);
}

void jv_free(jv_t* v) {
	if (v == NULL) {
		return;
	}
	free(v->text);
	for (size_t i = 0; i < v->count; ++i) {
		if (v->keys) free(v->keys[i]);
		jv_free(v->items[i]);
	}
	free(v->keys);
	free(v->items);
	free(v);
}

static void skip_space(reader_t* r) {
	while (r->p < r->end && (*r->p == ' ' || *r->p == '\t' || *r->p == '\n' || *r->p == '\r')) {
		++r->p;
	}
}

int json_hex_value(int c) {
	if (c >= '0' && c <= '9') return c - '0';
	if (c >= 'a' && c <= 'f') return c - 'a' + 10;
	if (c >= 'A' && c <= 'F') return c - 'A' + 10;
	return -1;
}

// Decodes a JSON string at r->p (which is at the opening quote). Escapes: \" \\ \/ \b \f \n \r \t \uXXXX below U+0080.
static char* read_string(reader_t* r, size_t* length_out) {
	size_t capacity = 16;
	size_t length = 0;
	char* out = malloc(capacity);
	if (out == NULL) {
		fail(r, "out of memory");
		return NULL;
	}
	++r->p;
	while (true) {
		if (r->p >= r->end) {
			fail(r, "unterminated string");
			break;
		}
		unsigned char c = (unsigned char)*r->p++;
		if (c == '"') {
			break;
		}
		if (c < 0x20) {
			fail(r, "control character in string");
			break;
		}
		if (c == '\\') {
			if (r->p >= r->end) {
				fail(r, "unterminated escape");
				break;
			}
			char e = *r->p++;
			switch (e) {
				case '"': c = '"'; break;
				case '\\': c = '\\'; break;
				case '/': c = '/'; break;
				case 'b': c = '\b'; break;
				case 'f': c = '\f'; break;
				case 'n': c = '\n'; break;
				case 'r': c = '\r'; break;
				case 't': c = '\t'; break;
				case 'u': {
					int code = 0;
					for (int i = 0; i < 4; ++i) {
						int h = (r->p < r->end) ? json_hex_value((unsigned char)*r->p) : -1;
						if (h < 0) {
							fail(r, "bad \\u escape");
							break;
						}
						code = code * 16 + h;
						++r->p;
					}
					if (!r->failed && code >= 0x80) {
						fail(r, "\\u escape above U+007F is not supported");
					}
					c = (unsigned char)code;
				} break;
				default:
					fail(r, "bad escape \\%c", e);
					break;
			}
			if (r->failed) {
				break;
			}
		}
		if (length + 2 > capacity) {
			capacity *= 2;
			char* grown = realloc(out, capacity);
			if (grown == NULL) {
				fail(r, "out of memory");
				break;
			}
			out = grown;
		}
		out[length++] = (char)c;
	}
	if (r->failed) {
		free(out);
		return NULL;
	}
	out[length] = '\0';
	*length_out = length;
	return out;
}

static jv_t* read_value(reader_t* r, unsigned depth);

static bool append_item(jv_t* parent, char* key, jv_t* item) {
	char** keys = parent->keys;
	jv_t** items = realloc(parent->items, (parent->count + 1) * sizeof(*items));
	if (items == NULL) {
		return false;
	}
	parent->items = items;
	if (key != NULL) {
		keys = realloc(parent->keys, (parent->count + 1) * sizeof(*keys));
		if (keys == NULL) {
			return false;
		}
		parent->keys = keys;
		keys[parent->count] = key;
	}
	items[parent->count] = item;
	++parent->count;
	return true;
}

static jv_t* read_value(reader_t* r, unsigned depth) {
	if (depth > MAX_DEPTH) {
		fail(r, "nesting deeper than %d", MAX_DEPTH);
		return NULL;
	}
	skip_space(r);
	if (r->p >= r->end) {
		fail(r, "unexpected end of input");
		return NULL;
	}
	jv_t* v = calloc(1, sizeof(*v));
	if (v == NULL) {
		fail(r, "out of memory");
		return NULL;
	}
	char c = *r->p;
	if (c == '"') {
		v->type = jv_string;
		v->text = read_string(r, &v->text_length);
	} else if (c == '{' || c == '[') {
		bool object = (c == '{');
		char close = object ? '}' : ']';
		v->type = object ? jv_object : jv_array;
		++r->p;
		skip_space(r);
		if (r->p < r->end && *r->p == close) {
			++r->p;
		} else {
			while (!r->failed) {
				char* key = NULL;
				if (object) {
					skip_space(r);
					if (r->p >= r->end || *r->p != '"') {
						fail(r, "expected a string key");
						break;
					}
					size_t key_length = 0;
					key = read_string(r, &key_length);
					if (key == NULL) {
						break;
					}
					for (size_t i = 0; i < v->count; ++i) {
						if (strcmp(v->keys[i], key) == 0) {
							fail(r, "duplicate key '%s'", key);
						}
					}
					skip_space(r);
					if (r->failed || r->p >= r->end || *r->p != ':') {
						fail(r, "expected ':' after key");
						free(key);
						break;
					}
					++r->p;
				}
				jv_t* item = read_value(r, depth + 1);
				if (item == NULL) {
					free(key);
					break;
				}
				if (!append_item(v, key, item)) {
					fail(r, "out of memory");
					free(key);
					jv_free(item);
					break;
				}
				skip_space(r);
				if (r->p < r->end && *r->p == ',') {
					++r->p;
				} else if (r->p < r->end && *r->p == close) {
					++r->p;
					break;
				} else {
					fail(r, "expected ',' or '%c'", close);
				}
			}
		}
	} else if (c == 't' || c == 'f' || c == 'n') {
		const char* word = (c == 't') ? "true" : (c == 'f') ? "false" : "null";
		size_t n = strlen(word);
		if ((size_t)(r->end - r->p) < n || strncmp(r->p, word, n) != 0) {
			fail(r, "bad literal");
		} else {
			r->p += n;
			v->type = (c == 'n') ? jv_null : jv_bool;
			v->boolean = (c == 't');
		}
	} else if (c == '-' || (c >= '0' && c <= '9')) {
		const char* start = r->p;
		++r->p;
		while (r->p < r->end && ((*r->p >= '0' && *r->p <= '9') || *r->p == '.' || *r->p == 'e' || *r->p == 'E' || *r->p == '+' || *r->p == '-')) {
			++r->p;
		}
		v->type = jv_number;
		v->text_length = (size_t)(r->p - start);
		v->text = strndup(start, v->text_length);
		if (v->text == NULL) {
			fail(r, "out of memory");
		}
	} else {
		fail(r, "unexpected character '%c'", c);
	}
	if (r->failed) {
		jv_free(v);
		return NULL;
	}
	return v;
}

const jv_t* jv_member(const jv_t* object, const char* key) {
	for (size_t i = 0; i < object->count; ++i) {
		if (strcmp(object->keys[i], key) == 0) {
			return object->items[i];
		}
	}
	return NULL;
}

jv_t* json_parse(const char* text, size_t length, char* error, size_t error_size) {
	reader_t r = { .p = text, .end = text + length, .error = error, .error_size = error_size };
	error[0] = '\0';
	if (length > MAX_TEXT) {
		snprintf(error, error_size, "input larger than %d bytes", MAX_TEXT);
		return NULL;
	}
	jv_t* root = read_value(&r, 0);
	if (root != NULL) {
		skip_space(&r);
		if (r.p != r.end) {
			fail(&r, "trailing text after the top-level value");
		}
	}
	if (r.failed) {
		jv_free(root);
		return NULL;
	}
	return root;
}
