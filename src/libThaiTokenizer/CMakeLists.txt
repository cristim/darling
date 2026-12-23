# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libThaiTokenizer)

set(DYLIB_INSTALL_NAME "/usr/lib/libThaiTokenizer.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(ThaiTokenizer SHARED
	src/Functions.c
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS ThaiTokenizer DESTINATION libexec/darling/usr/lib)

target_link_libraries(ThaiTokenizer PRIVATE system darlingstubs)
