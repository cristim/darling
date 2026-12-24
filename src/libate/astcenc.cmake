# SPDX-License-Identifier: GPL-3.0-only
# The library sources of ARM's astc-encoder (Apache-2.0, a submodule) that encode_astc.cpp needs,
# and how they are built. Included by the dylib and by the host tests.
set(LIBATE_ASTCENC_DIR ${CMAKE_CURRENT_LIST_DIR}/../external/darling-astc-encoder
	CACHE PATH "checkout of astc-encoder")
set(LIBATE_ASTCENC_SOURCES)
foreach(name averages_and_directions block_sizes color_quantize color_unquantize compress_symbolic
		compute_variance decompress_symbolic entry find_best_partitioning
		ideal_endpoints_and_weights image integer_sequence mathlib mathlib_softfloat
		partition_tables percentile_tables pick_best_endpoint_format quantization symbolic_physical
		weight_align weight_quant_xfer_tables)
	list(APPEND LIBATE_ASTCENC_SOURCES ${LIBATE_ASTCENC_DIR}/Source/astcenc_${name}.cpp)
endforeach()

# C++14 is what upstream is written in; it has no try, throw, dynamic_cast or typeid; its symbols
# stay inside the image; no fused multiply-add, so that every build picks the same blocks (upstream's
# "invariant" setting).
# No SIMD but NEON: the ISA macros that upstream would derive from the compiler's target are fixed at
# 0, so that x86_64 gets the plain C vectors. ASTCENC_NEON is left to the header's __aarch64__ test,
# as one compile command makes both slices of the fat dylib. BLOCK_MAX_TEXELS=64 (8x8, the largest
# footprint encoded) shrinks the tables of every context.
set_source_files_properties(${LIBATE_ASTCENC_SOURCES} ${CMAKE_CURRENT_LIST_DIR}/src/core/encode_astc.cpp
	PROPERTIES
	COMPILE_OPTIONS "-std=c++14;-fno-exceptions;-fno-rtti;-fvisibility=hidden;-ffp-contract=off"
	COMPILE_DEFINITIONS
	"ASTCENC_SSE=0;ASTCENC_AVX=0;ASTCENC_SVE=0;ASTCENC_POPCNT=0;ASTCENC_F16C=0;ASTCENC_BLOCK_MAX_TEXELS=64")
# encode_astc.cpp defines prepare_angular_tables, which runs upstream's once (see there)
set_property(SOURCE ${LIBATE_ASTCENC_DIR}/Source/astcenc_weight_align.cpp APPEND PROPERTY
	COMPILE_DEFINITIONS prepare_angular_tables=ate_astcenc_angular_tables)
