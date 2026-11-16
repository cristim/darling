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

// Records what clients send to the com.apple.frontboard.systemappservices stand-in. The protocol is not documented, so
// every message is described (key names and value types only, never values) and each distinct kind is logged once.

#ifndef SYSTEMAPPSERVICESD_MESSAGES_H
#define SYSTEMAPPSERVICESD_MESSAGES_H

#include <stdbool.h>
#include <xpc/xpc.h>

// Describes `message` and counts it. The first time a kind is seen, one line is written to stderr: its key names with
// value types (nested dictionaries and arrays included), the selector when the message carries one, and whether a reply
// is expected. A kind is the key/type structure plus the selector.
void messages_record(xpc_connection_t peer, xpc_object_t message, bool reply_expected);

// Writes one line for each kind whose count changed since the last call (at most 64 lines), and nothing when no message was
// recorded since then.
void messages_log_table(void);

// One line on stderr, prefixed with the time and the daemon's name.
void messages_log(const char* format, ...) __attribute__((format(printf, 1, 2)));

#endif
