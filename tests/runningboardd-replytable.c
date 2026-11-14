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

// Host test for src/runningboardd/replytable.c (the reply-table parser). The values used here are made up; the table
// format carries no protocol knowledge.

#include "../src/runningboardd/replytable.h"

#include <stdio.h>
#include <string.h>

static int failures = 0;

#define CHECK(condition, ...) do { if (!(condition)) { fprintf(stderr, "FAIL line %d: ", __LINE__); fprintf(stderr, __VA_ARGS__); fputc('\n', stderr); ++failures; } } while (0)

static rt_table_t* parse(const char* text, char* error, size_t error_size) {
	return rt_parse(text, strlen(text), error, error_size);
}

static const rt_node_t* child(const rt_node_t* dictionary, const char* key) {
	for (size_t i = 0; i < dictionary->count; ++i) {
		if (strcmp(dictionary->keys[i], key) == 0) {
			return dictionary->items[i];
		}
	}
	return NULL;
}

static void expect_error(const char* label, const char* text, const char* fragment) {
	char error[256];
	rt_table_t* table = parse(text, error, sizeof(error));
	CHECK(table == NULL, "%s: parse succeeded but must fail", label);
	if (table != NULL) {
		rt_free(table);
		return;
	}
	CHECK(strstr(error, fragment) != NULL, "%s: error '%s' does not mention '%s'", label, error, fragment);
}

int main(void) {
	char error[256];
	const char* good =
		"{ \"op:\": { \"t\": \"dictionary\", \"v\": {"
		"  \"s\": {\"t\":\"string\",\"v\":\"a\\\"b\\u0041\"},"
		"  \"i\": {\"t\":\"int64\",\"v\":-9223372036854775808},"
		"  \"u\": {\"t\":\"uint64\",\"v\":18446744073709551615},"
		"  \"b\": {\"t\":\"bool\",\"v\":true},"
		"  \"d\": {\"t\":\"data\",\"v\":\"00ff10\"},"
		"  \"n\": {\"t\":\"null\"},"
		"  \"a\": {\"t\":\"array\",\"v\":[{\"t\":\"int64\",\"v\":1},{\"t\":\"string\",\"v\":\"x\"}]},"
		"  \"m\": {\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"bool\",\"v\":false}}}"
		"} }, \"other:\": {\"t\":\"dictionary\",\"v\":{}} }";
	rt_table_t* table = parse(good, error, sizeof(error));
	CHECK(table != NULL, "valid table rejected: %s", error);
	if (table != NULL) {
		CHECK(rt_selector_count(table) == 2, "selector count");
		CHECK(rt_lookup(table, "missing:") == NULL, "lookup of a missing selector must be NULL");
		const rt_node_t* reply = rt_lookup(table, "op:");
		CHECK(reply != NULL && reply->type == rt_dictionary && reply->count == 8, "reply dictionary");
		if (reply != NULL && reply->count == 8) {
			CHECK(strcmp((const char*)child(reply, "s")->bytes, "a\"bA") == 0, "string with escapes");
			CHECK(child(reply, "i")->type == rt_int64 && child(reply, "i")->i64 == INT64_MIN, "int64 minimum");
			CHECK(child(reply, "u")->type == rt_uint64 && child(reply, "u")->u64 == UINT64_MAX, "uint64 maximum");
			CHECK(child(reply, "b")->type == rt_bool && child(reply, "b")->boolean, "bool true");
			CHECK(child(reply, "d")->type == rt_data && child(reply, "d")->bytes_length == 3 && child(reply, "d")->bytes[0] == 0x00 &&
				child(reply, "d")->bytes[1] == 0xff && child(reply, "d")->bytes[2] == 0x10, "data bytes");
			CHECK(child(reply, "n")->type == rt_null, "null");
			CHECK(child(reply, "a")->type == rt_array && child(reply, "a")->count == 2 && child(reply, "a")->items[0]->i64 == 1 &&
				strcmp((const char*)child(reply, "a")->items[1]->bytes, "x") == 0, "array");
			CHECK(child(reply, "m")->type == rt_dictionary && child(reply, "m")->count == 1 && !child(child(reply, "m"), "k")->boolean, "nested dictionary");
		}
		const rt_node_t* empty = rt_lookup(table, "other:");
		CHECK(empty != NULL && empty->count == 0, "empty reply dictionary");
		rt_free(table);
	}

	table = parse("{}", error, sizeof(error));
	CHECK(table != NULL && rt_selector_count(table) == 0, "empty table must be valid");
	rt_free(table);

	expect_error("not json", "xyz", "unexpected character");
	expect_error("empty input", "", "unexpected end");
	expect_error("trailing text", "{} x", "trailing");
	expect_error("array at top", "[]", "keyed by selector");
	expect_error("unterminated string", "{\"a", "unterminated");
	expect_error("duplicate selector", "{\"a\":{\"t\":\"dictionary\",\"v\":{}},\"a\":{\"t\":\"dictionary\",\"v\":{}}}", "duplicate key");
	expect_error("duplicate reply key", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"null\"},\"k\":{\"t\":\"null\"}}}}", "duplicate key");
	expect_error("reply not a dictionary", "{\"a\":{\"t\":\"string\",\"v\":\"x\"}}", "must be a dictionary");
	expect_error("unknown type", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"float\",\"v\":1}}}}", "unknown type");
	expect_error("missing t", "{\"a\":{\"v\":{}}}", "missing string member t");
	expect_error("extra member", "{\"a\":{\"t\":\"dictionary\",\"v\":{},\"x\":1}}", "unknown member");
	expect_error("missing v", "{\"a\":{\"t\":\"dictionary\"}}", "needs v");
	expect_error("null with v", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"null\",\"v\":1}}}}", "null takes no v");
	expect_error("int64 too large", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"int64\",\"v\":9223372036854775808}}}}", "in range");
	expect_error("uint64 negative", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"uint64\",\"v\":-1}}}}", "not negative");
	expect_error("int64 fraction", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"int64\",\"v\":1.5}}}}", "in range");
	expect_error("int64 as string", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"int64\",\"v\":\"1\"}}}}", "needs an integer");
	expect_error("bool as number", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"bool\",\"v\":1}}}}", "bool needs");
	expect_error("odd hex", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"data\",\"v\":\"abc\"}}}}", "even number of hex");
	expect_error("bad hex", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"data\",\"v\":\"zz\"}}}}", "not hex");
	expect_error("array as object", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"array\",\"v\":{}}}}}", "needs a JSON array");
	expect_error("non-ascii escape", "{\"a\":{\"t\":\"dictionary\",\"v\":{\"k\":{\"t\":\"string\",\"v\":\"\\u00e9\"}}}}", "not supported");

	// nesting beyond the limit is an error, not a stack overflow
	char deep[1024];
	size_t n = 0;
	for (int i = 0; i < 40; ++i) n += (size_t)snprintf(deep + n, sizeof(deep) - n, "[");
	expect_error("too deep", deep, "nesting");

	if (failures == 0) {
		printf("PASS: runningboardd reply table parser\n");
	}
	return failures ? 1 : 0;
}
