# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libpartition2_dynamic)

set(DYLIB_INSTALL_NAME "/usr/lib/libpartition2_dynamic.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(partition2_dynamic SHARED
	src/Functions.c
	src/Data.c
	src/Classes.m
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS partition2_dynamic DESTINATION libexec/darling/usr/lib)

target_link_libraries(partition2_dynamic PRIVATE system darlingstubs objc Foundation)
