# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libTelephonyUtilDynamic)

set(DYLIB_INSTALL_NAME "/usr/lib/libTelephonyUtilDynamic.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(TelephonyUtilDynamic SHARED
	src/Functions1.c
	src/Functions2.c
	src/Functions3.c
	src/Functions4.c
	src/Data.c
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS TelephonyUtilDynamic DESTINATION libexec/darling/usr/lib)

target_link_libraries(TelephonyUtilDynamic PRIVATE system darlingstubs CoreFoundation)
