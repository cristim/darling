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

// See replytable.h for the file format. The typed layer: JSON values (jsonread.h) interpreted as typed reply values.

#include "replytable.h"

#include "jsonread.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct rt_table {
	char** selectors;
	rt_node_t** replies;
	size_t count;
};

static void node_free(rt_node_t* n) {
	if (n == NULL) {
		return;
	}
	free(n->bytes);
	for (size_t i = 0; i < n->count; ++i) {
		if (n->keys) free(n->keys[i]);
		node_free(n->items[i]);
	}
	free(n->keys);
	free(n->items);
	free(n);
}

static rt_node_t* build_node(const jv_t* typed, unsigned depth, char* error, size_t error_size, const char* where);

static bool fill_aggregate(rt_node_t* node, const jv_t* value, bool dictionary, unsigned depth, char* error, size_t error_size, const char* where) {
	node->count = value->count;
	node->items = calloc(value->count ? value->count : 1, sizeof(*node->items));
	if (dictionary) {
		node->keys = calloc(value->count ? value->count : 1, sizeof(*node->keys));
	}
	if (node->items == NULL || (dictionary && node->keys == NULL)) {
		snprintf(error, error_size, "%s: out of memory", where);
		return false;
	}
	for (size_t i = 0; i < value->count; ++i) {
		char child_where[160];
		snprintf(child_where, sizeof(child_where), "%s.%s", where, dictionary ? value->keys[i] : "[]");
		if (dictionary) {
			node->keys[i] = strdup(value->keys[i]);
			if (node->keys[i] == NULL) {
				snprintf(error, error_size, "%s: out of memory", where);
				return false;
			}
		}
		node->items[i] = build_node(value->items[i], depth + 1, error, error_size, child_where);
		if (node->items[i] == NULL) {
			return false;
		}
	}
	return true;
}

static rt_node_t* build_node(const jv_t* typed, unsigned depth, char* error, size_t error_size, const char* where) {
	if (typed->type != jv_object) {
		snprintf(error, error_size, "%s: expected a {\"t\", \"v\"} object", where);
		return NULL;
	}
	for (size_t i = 0; i < typed->count; ++i) {
		if (strcmp(typed->keys[i], "t") != 0 && strcmp(typed->keys[i], "v") != 0) {
			snprintf(error, error_size, "%s: unknown member '%s' (only t and v)", where, typed->keys[i]);
			return NULL;
		}
	}
	const jv_t* t = jv_member(typed, "t");
	const jv_t* v = jv_member(typed, "v");
	if (t == NULL || t->type != jv_string) {
		snprintf(error, error_size, "%s: missing string member t", where);
		return NULL;
	}
	rt_node_t* node = calloc(1, sizeof(*node));
	if (node == NULL) {
		snprintf(error, error_size, "%s: out of memory", where);
		return NULL;
	}
	bool ok = true;
	if (strcmp(t->text, "null") == 0) {
		node->type = rt_null;
		if (v != NULL) {
			snprintf(error, error_size, "%s: null takes no v", where);
			ok = false;
		}
	} else if (v == NULL) {
		snprintf(error, error_size, "%s: type %s needs v", where, t->text);
		ok = false;
	} else if (strcmp(t->text, "bool") == 0) {
		node->type = rt_bool;
		node->boolean = v->boolean;
		if (v->type != jv_bool) {
			snprintf(error, error_size, "%s: bool needs true or false", where);
			ok = false;
		}
	} else if (strcmp(t->text, "int64") == 0 || strcmp(t->text, "uint64") == 0) {
		bool is_signed = (t->text[0] == 'i');
		node->type = is_signed ? rt_int64 : rt_uint64;
		char* end = NULL;
		errno = 0;
		if (v->type != jv_number || (!is_signed && v->text[0] == '-')) {
			snprintf(error, error_size, "%s: %s needs an integer%s", where, t->text, is_signed ? "" : " (not negative)");
			ok = false;
		} else if (is_signed) {
			node->i64 = strtoll(v->text, &end, 10);
		} else {
			node->u64 = strtoull(v->text, &end, 10);
		}
		if (ok && (errno == ERANGE || end == NULL || *end != '\0')) {
			snprintf(error, error_size, "%s: '%s' is not a %s integer in range", where, v->text, t->text);
			ok = false;
		}
	} else if (strcmp(t->text, "string") == 0) {
		node->type = rt_string;
		if (v->type != jv_string) {
			snprintf(error, error_size, "%s: string needs a JSON string", where);
			ok = false;
		} else {
			node->bytes = (unsigned char*)strdup(v->text);
			node->bytes_length = v->text_length;
			if (node->bytes == NULL) {
				snprintf(error, error_size, "%s: out of memory", where);
				ok = false;
			}
		}
	} else if (strcmp(t->text, "data") == 0) {
		node->type = rt_data;
		if (v->type != jv_string || (v->text_length % 2) != 0) {
			snprintf(error, error_size, "%s: data needs a string of an even number of hex digits", where);
			ok = false;
		} else {
			node->bytes_length = v->text_length / 2;
			node->bytes = malloc(node->bytes_length ? node->bytes_length : 1);
			for (size_t i = 0; ok && i < node->bytes_length; ++i) {
				int hi = json_hex_value((unsigned char)v->text[2 * i]);
				int lo = json_hex_value((unsigned char)v->text[2 * i + 1]);
				if (node->bytes == NULL || hi < 0 || lo < 0) {
					snprintf(error, error_size, "%s: data is not hex", where);
					ok = false;
				} else {
					node->bytes[i] = (unsigned char)(hi * 16 + lo);
				}
			}
		}
	} else if (strcmp(t->text, "array") == 0 || strcmp(t->text, "dictionary") == 0) {
		bool dictionary = (t->text[0] == 'd');
		node->type = dictionary ? rt_dictionary : rt_array;
		if (v->type != (dictionary ? jv_object : jv_array)) {
			snprintf(error, error_size, "%s: %s needs a JSON %s", where, t->text, dictionary ? "object" : "array");
			ok = false;
		} else {
			ok = fill_aggregate(node, v, dictionary, depth, error, error_size, where);
		}
	} else {
		snprintf(error, error_size, "%s: unknown type '%s'", where, t->text);
		ok = false;
	}
	if (!ok) {
		node_free(node);
		return NULL;
	}
	return node;
}

rt_table_t* rt_parse(const char* text, size_t length, char* error, size_t error_size) {
	jv_t* root = json_parse(text, length, error, error_size);
	if (root == NULL) {
		return NULL;
	}
	rt_table_t* table = calloc(1, sizeof(*table));
	bool ok = table != NULL;
	if (!ok) {
		snprintf(error, error_size, "out of memory");
	} else if (root->type != jv_object) {
		snprintf(error, error_size, "top level must be an object keyed by selector");
		ok = false;
	} else {
		table->selectors = calloc(root->count ? root->count : 1, sizeof(*table->selectors));
		table->replies = calloc(root->count ? root->count : 1, sizeof(*table->replies));
		ok = table->selectors != NULL && table->replies != NULL;
		if (!ok) {
			snprintf(error, error_size, "out of memory");
		}
		for (size_t i = 0; ok && i < root->count; ++i) {
			char where[160];
			snprintf(where, sizeof(where), "%.100s", root->keys[i]);
			rt_node_t* reply = build_node(root->items[i], 0, error, error_size, where);
			if (reply == NULL) {
				ok = false;
			} else if (reply->type != rt_dictionary) {
				snprintf(error, error_size, "%s: a reply must be a dictionary", where);
				node_free(reply);
				ok = false;
			} else {
				table->selectors[i] = strdup(root->keys[i]);
				table->replies[i] = reply;
				table->count = i + 1;
				ok = table->selectors[i] != NULL;
			}
		}
	}
	jv_free(root);
	if (!ok) {
		rt_free(table);
		return NULL;
	}
	return table;
}

const rt_node_t* rt_lookup(const rt_table_t* table, const char* selector) {
	for (size_t i = 0; table != NULL && i < table->count; ++i) {
		if (strcmp(table->selectors[i], selector) == 0) {
			return table->replies[i];
		}
	}
	return NULL;
}

size_t rt_selector_count(const rt_table_t* table) {
	return table->count;
}

void rt_free(rt_table_t* table) {
	if (table == NULL) {
		return;
	}
	for (size_t i = 0; i < table->count; ++i) {
		free(table->selectors[i]);
		node_free(table->replies[i]);
	}
	free(table->selectors);
	free(table->replies);
	free(table);
}
