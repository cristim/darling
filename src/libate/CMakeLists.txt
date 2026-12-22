# SPDX-License-Identifier: GPL-3.0-only
project(libate)

# Clean-room /usr/lib/libate.dylib (Apple Texture Encoder). The dylib is built for the tests only
# until every export is implemented: it has no install rule yet.
set(DYLIB_INSTALL_NAME "/usr/lib/libate.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "3.0.9")

add_darling_library(ate SHARED
	src/api.c
	src/object.m
	src/core/encoder.c
	src/core/formats.c
)
target_include_directories(ate PRIVATE include src)
make_fat(ate)
target_link_libraries(ate system objc)
