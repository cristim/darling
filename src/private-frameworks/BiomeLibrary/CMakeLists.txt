# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(BiomeLibrary)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "246.25.0")

set(FRAMEWORK_VERSION "A")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework(BiomeLibrary
	CURRENT_VERSION
	PRIVATE
	VERSION ${FRAMEWORK_VERSION}

	SOURCES
		src/Functions1.c
		src/Functions2.c
		src/Functions3.c
		src/Functions4.c
		src/Functions5.c
		src/Functions6.c
		src/Functions7.c
		src/Functions8.c
		src/Functions9.c
		src/Functions10.c
		src/Functions11.c
		src/Functions12.c
		src/Functions13.c
		src/Functions14.c
		src/Functions15.c
		src/Functions16.c
		src/Functions17.c
		src/Data.c
		src/Classes.m

	DEPENDENCIES
		system
		darlingstubs
		objc
		Foundation
)
