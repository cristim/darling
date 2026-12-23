# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(UniversalAccessCore)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "236.0.0")

set(FRAMEWORK_VERSION "A")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework(UniversalAccessCore
	CURRENT_VERSION
	PRIVATE
	PARENT "UniversalAccess"
	VERSION ${FRAMEWORK_VERSION}

	SOURCES
		src/Functions1.c
		src/Functions2.c
		src/Data.c
		src/Classes.m

	DEPENDENCIES
		system
		darlingstubs
		objc
		Foundation
		CoreFoundation
)
reexport(UniversalAccessCore UAPreferences ${CMAKE_CURRENT_BINARY_DIR}/../../libUAPreferences/libUAPreferences.dylib)
