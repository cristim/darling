# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Darling Developers

project(libusd_ms)

set(DYLIB_INSTALL_NAME "/usr/lib/usd/libusd_ms.dylib")
set(DYLIB_COMPAT_VERSION "0.0.0")
set(DYLIB_CURRENT_VERSION "23.3.1")

# The names come from 64-bit SDK stubs, and the runtime they call is 64-bit only.
set(DARLING_LIB_64BIT_ONLY TRUE)
add_darling_library(usd_ms SHARED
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
	src/Functions18.c
	src/Functions19.c
	src/Functions20.c
	src/Functions21.c
	src/Functions22.c
	src/Functions23.c
	src/Functions24.c
	src/Functions25.c
	src/Functions26.c
	src/Functions27.c
	src/Functions28.c
	src/Functions29.c
	src/Functions30.c
	src/Functions31.c
	src/Functions32.c
	src/Functions33.c
	src/Functions34.c
	src/Functions35.c
	src/Functions36.c
	src/Functions37.c
	src/Functions38.c
	src/Functions39.c
	src/Functions40.c
	src/Functions41.c
	src/Functions42.c
	src/Functions43.c
	src/Functions44.c
	src/Functions45.c
	src/Functions46.c
	src/Functions47.c
	src/Functions48.c
	src/Functions49.c
	src/Functions50.c
	src/Functions51.c
	src/Functions52.c
	src/Functions53.c
	src/Functions54.c
	src/Data.c
)
set(DARLING_LIB_64BIT_ONLY FALSE)

install(TARGETS usd_ms DESTINATION libexec/darling/usr/lib/usd)

target_link_libraries(usd_ms PRIVATE system darlingstubs)
