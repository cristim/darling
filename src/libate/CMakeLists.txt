# SPDX-License-Identifier: GPL-3.0-only
project(libate)

# Clean-room /usr/lib/libate.dylib (Apple Texture Encoder).
set(DYLIB_INSTALL_NAME "/usr/lib/libate.dylib")
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "3.0.9")

# bc7enc_rdo (MIT or public domain), a submodule; rgbcx, bc7enc and bc7decomp are built.
set(LIBATE_BC7ENC_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../external/darling-bc7enc_rdo)
include(astcenc.cmake)

add_darling_library(ate SHARED
	src/api.c
	src/object.m
	src/core/decode.c
	src/core/decode_astc.c
	src/core/decode_bc6.c
	src/core/decode_bc_extra.c
	src/core/decode_bc_vendor.cpp
	src/core/encode.c
	src/core/encode_astc.cpp
	src/core/encode_bc_vendor.cpp
	src/core/encoder.c
	src/core/features.c
	src/core/formats.c
	src/core/texel.c
	${LIBATE_BC7ENC_DIR}/bc7decomp.cpp
	${LIBATE_BC7ENC_DIR}/bc7enc.cpp
	${LIBATE_BC7ENC_DIR}/rgbcx.cpp
	${LIBATE_ASTCENC_SOURCES}
)
target_include_directories(ate PRIVATE include src ${LIBATE_BC7ENC_DIR} ${LIBATE_ASTCENC_DIR}/Source)
make_fat(ate)
target_link_libraries(ate system objc cxx darling_texturecodec)

# Only the entry points of the SDK libate.tbd are exported (not the OS_at_encoder class symbols or
# the ate_* helpers). tests/exports.sh checks it.
set_property(TARGET ate APPEND_STRING PROPERTY LINK_FLAGS
	" -Wl,-exported_symbols_list,${CMAKE_CURRENT_SOURCE_DIR}/libate.exp")
set_property(TARGET ate APPEND PROPERTY LINK_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/libate.exp)
install(TARGETS ate DESTINATION libexec/darling/usr/lib)
install(FILES ${LIBATE_ASTCENC_DIR}/LICENSE.txt
	DESTINATION libexec/darling/usr/share/licenses/darling-libate RENAME LICENSE-astc-encoder)
install(FILES ${LIBATE_BC7ENC_DIR}/LICENSE
	DESTINATION libexec/darling/usr/share/licenses/darling-libate RENAME LICENSE-bc7enc_rdo)

# Native test of the object shell: run it in a guest with DYLD_LIBRARY_PATH naming a copy of the
# built libate.dylib. Not installed, and built only when asked for.
add_darling_executable(libate_test_object tests/test_object.m)
set_target_properties(libate_test_object PROPERTIES EXCLUDE_FROM_ALL TRUE)
target_include_directories(libate_test_object PRIVATE include)
target_link_libraries(libate_test_object ate objc)
