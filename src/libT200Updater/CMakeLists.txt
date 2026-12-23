# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libT200Updater)

set(DYLIB_INSTALL_NAME "/usr/lib/updaters/libT200Updater.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(T200Updater SHARED
	src/Functions.c
	src/Data.c
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS T200Updater DESTINATION libexec/darling/usr/lib/updaters)

target_link_libraries(T200Updater PRIVATE system darlingstubs CoreFoundation)
