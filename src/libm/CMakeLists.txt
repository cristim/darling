project(darling-libsystem_m)

cmake_minimum_required(VERSION 3.13)
enable_language(C ASM)

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -D__DARWIN_UNIX03 -fPIC -w -ggdb -O0 -DBUILDING_FOR_CARBONCORE_LEGACY -funroll-loops") # -DBUILDING_FOR_CARBONCORE_LEGACY")
set(CMAKE_ASM_FLAGS "${CMAKE_ASM_FLAGS} -DBUILDING_FOR_CARBONCORE_LEGACY")
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -nostdlib")

include_directories(${CMAKE_CURRENT_SOURCE_DIR}/Source)
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/../libc/darwin)
add_definitions(-DPRIVATE)

# With arm64 and an Intel slice (x86_64 and/or i386) enabled each slice is compiled on its own, with
# its own sources, include paths, definitions and flags (see the per-slice libraries below).
if (TARGET_ARM64 AND (TARGET_x86_64 OR TARGET_i386))
	set(LIBM_DUAL TRUE)
else ()
	set(LIBM_DUAL FALSE)
endif ()

if (LIBM_DUAL)
	# set per slice on the slice libraries below
elseif (TARGET_i386 OR TARGET_x86_64)
	set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -msse -msse2 -msse3")
	include_directories(${CMAKE_CURRENT_SOURCE_DIR}/Source/Intel)
	add_definitions(-Dmovsxw=movsw)
elseif (TARGET_ARM64)
	include_directories(${CMAKE_CURRENT_SOURCE_DIR}/Source/ARM)
	add_definitions(-DARMLIBM_FENV_SUPPORT)
endif ()

set(libm_sources
	Source/abs.c
	Source/sincos.c
	Source/exp10.c
	Source/simd_invert.c
	Source/simd_identity.c
	#Source/nan.c
	#Source/nanl.c
	#Source/version_info.c
)
set_source_files_properties(Source/sincos.c PROPERTIES COMPILE_FLAGS "-fno-builtin")
# pow(10, x) is otherwise folded into __exp10, the very function being defined
set_source_files_properties(Source/exp10.c PROPERTIES COMPILE_FLAGS "-fno-builtin")

# The sources of each architecture. A build with both slices gives each slice its own list.
set(libm_intel_sources
		Source/Intel/acos.c
		Source/Intel/asin.c
		Source/Intel/atan.c
		Source/Intel/complex.c
		Source/Intel/containsNothingIntel.c
		Source/Intel/e_acosh.c
		Source/Intel/e_atanh.c
		Source/Intel/e_cosh.c
		Source/Intel/e_j0.c
		Source/Intel/e_j1.c
		Source/Intel/e_jn.c
		Source/Intel/e_sinh.c
		Source/Intel/expf_logf_powf.c
		Source/Intel/fenv.c
		Source/Intel/fmaf.c
		Source/Intel/nan.c
		Source/Intel/nanl.c
		Source/Intel/rndtol.c
		Source/Intel/s_asinh.c
		Source/Intel/sincostan.c
		Source/Intel/s_matherr.c
		Source/Intel/s_tanh.c
		Source/Intel/xmm_arcsincostan.c
		Source/Intel/xmm_erfgamma.c
		Source/Intel/xmm_exp.c
		Source/Intel/xmm_fma.c
		Source/Intel/xmm_log.c
		Source/Intel/xmm_misc.c
		Source/Intel/xmm_nextafter.c
		Source/Intel/xmm_power.c
		Source/Intel/xmm_remainder.c
		Source/Intel/xmm_sqrt.c

		Source/Intel/acosf.S
		Source/Intel/acoshf.S
		Source/Intel/asinf.S
		Source/Intel/asinhf.S
		Source/Intel/atan2f.S
		Source/Intel/atanf.S
		Source/Intel/atanhf.S
		Source/Intel/cbrtf.S
		Source/Intel/ceilf.S
		Source/Intel/ceill.S
		Source/Intel/ceil.S
		Source/Intel/copysign.S
		Source/Intel/coshf.S
		Source/Intel/cosh.S
		Source/Intel/e_acos.S
		Source/Intel/e_asin.S
		Source/Intel/e_atan2.S
		Source/Intel/e_cbrtl.S
		Source/Intel/e_exp.S
		Source/Intel/e_log10.S
		Source/Intel/e_log.S
		Source/Intel/e_remainder.S
		#Source/Intel/e_remquol.S
		Source/Intel/e_sqrt.S
		Source/Intel/exp2f.S
		Source/Intel/exp2.S
		Source/Intel/expf.S
		Source/Intel/expl.S
		Source/Intel/expm1f.S
		Source/Intel/expm1.S
		Source/Intel/exp.S
		Source/Intel/floorf.S
		Source/Intel/floorl.S
		Source/Intel/floor.S
		Source/Intel/fmaxfminfdim.S
		Source/Intel/fmod.S
		Source/Intel/frexp.S
		Source/Intel/fyl2x.S
		Source/Intel/hypotf.S
		Source/Intel/hypotl.S
		Source/Intel/hypot.S
		Source/Intel/ilogb.S
		Source/Intel/log10f.S
		Source/Intel/log2f.S
		Source/Intel/log2.S
		Source/Intel/logf.S
		# log.S provides double log2 (BASE2) when built with BUILDING_FOR_CARBONCORE_LEGACY
		Source/Intel/log.S
		Source/Intel/lrintl.S
		Source/Intel/lroundf.S
		Source/Intel/lroundl.S
		Source/Intel/lround.S
		Source/Intel/modff.S
		Source/Intel/modfl.S
		Source/Intel/modf.S
		Source/Intel/nearbyintf.S
		Source/Intel/nearbyintl.S
		Source/Intel/nearbyint.S
		Source/Intel/nextafterf.S
		Source/Intel/nextafterl.S
		Source/Intel/nextafter.S
		#Source/Intel/powf.S
		Source/Intel/rintf.S
		Source/Intel/rintl.S
		Source/Intel/rint.S
		Source/Intel/roundf.S
		Source/Intel/roundl.S
		Source/Intel/round.S
		Source/Intel/s_atan.S
		Source/Intel/scalbnf.S
		Source/Intel/scalbnl.S
		Source/Intel/scalbn.S
		Source/Intel/s_cosisin.S
		Source/Intel/s_cos.S
		#Source/Intel/s_ilogb.S
		Source/Intel/sinfcosf.S
		Source/Intel/sinhf.S
		Source/Intel/sinh.S
		Source/Intel/s_log1p.S
		#Source/Intel/s_logb.S
		Source/Intel/s_rint.S
		#Source/Intel/s_significand.S
		Source/Intel/s_sin.S
		Source/Intel/s_tan.S
		Source/Intel/tanf.S
		Source/Intel/tanhf.S
		Source/Intel/tanh.S
		Source/Intel/truncf.S
		Source/Intel/truncl.S
		Source/Intel/trunc.S
)
# ARM64 / arm64e libm sources.
#
# Most transcendentals come from FreeBSD msun (also the basis of openlibm).
# Two filename conventions coexist, by design:
#   * `*_freeBSD.c`  — files that were already present under this name in
#                      the baseline ARM port; kept verbatim to preserve
#                      git history and avoid churn.
#   * `e_*.c / s_*.c / k_*.c` — newly-ported openlibm sources, named with
#                      their canonical fdlibm/openlibm filename (the same
#                      convention Source/Intel uses for its C files), so a
#                      future openlibm bump is a mechanical diff.
#
# Hardware-accelerated wrappers (FSQRT, FRINT*, FCVT*, FABS, FMIN/MAX,
# FMADD, copysign via BSL/BIT) live in `arm64_builtins.c` — and only the
# wrappers whose __builtin_ actually lowers to an instruction. Builtins
# like __builtin_sin/__builtin_pow that reduce back to a libm call are
# NOT used here (they would self-recurse).
set(libm_arm_sources
		# transcendentals — double and float
		Source/ARM/acos_freeBSD.c
		Source/ARM/acosf_freeBSD.c
		Source/ARM/acosh_freeBSD.c
		Source/ARM/acoshf_freeBSD.c
		Source/ARM/asin_freeBSD.c
		Source/ARM/asinf_freeBSD.c
		Source/ARM/asinh_freeBSD.c
		Source/ARM/asinhf_freeBSD.c
		Source/ARM/s_atan.c
		Source/ARM/e_atan2.c
		Source/ARM/e_atan2f.c
		Source/ARM/s_atanf.c
		Source/ARM/atanh_freeBSD.c
		Source/ARM/atanhf_freeBSD.c
		Source/ARM/cbrt.c
		Source/ARM/s_cbrtf.c
		Source/ARM/cosh_freeBSD.c
		Source/ARM/coshf_freeBSD.c
		Source/ARM/exp_freeBSD.c
		Source/ARM/expf_freeBSD.c
		Source/ARM/exp2_freeBSD.c
		Source/ARM/exp2f_freeBSD.c
		Source/ARM/expm1_freeBSD.c
		Source/ARM/expm1f_freeBSD.c
		# fma / fmaf now come from arm64_builtins.c (__builtin_fma → FMADD).
		# Source/ARM/fma_freeBSD.c was a software Dekker fallback for targets
		# without hardware FMA; ARM64 always has FMADD so we drop it.
		Source/ARM/fmod_freeBSD.c
		Source/ARM/fmodf.c
		Source/ARM/e_hypot.c
		Source/ARM/e_hypotf.c
		Source/ARM/log.c		# Apple: log10 + log1p (table-based)
		Source/ARM/log_freeBSD.c
		Source/ARM/logf_freeBSD.c
		Source/ARM/log2_freeBSD.c
		Source/ARM/log10f_freeBSD.c
		Source/ARM/log2f_freeBSD.c
		Source/ARM/log1pf_freeBSD.c
		Source/ARM/e_pow.c
		Source/ARM/e_powf.c
		Source/ARM/sinh_freeBSD.c
		Source/ARM/sinhf_freeBSD.c
		Source/ARM/s_sin.c
		Source/ARM/s_cos.c
		Source/ARM/s_tan.c
		Source/ARM/s_sinf.c
		Source/ARM/s_cosf.c
		Source/ARM/s_tanf.c
		Source/ARM/tanh_freeBSD.c
		Source/ARM/tanhf_freeBSD.c
		# bessel / gamma / error
		Source/ARM/erf.c
		Source/ARM/erfc.c
		Source/ARM/erfcf.c
		Source/ARM/erff.c
		Source/ARM/j0y0_freeBSD.c
		Source/ARM/j1y1_freeBSD.c
		Source/ARM/jnyn_freeBSD.c
		Source/ARM/lgamma.c
		Source/ARM/lgammaf.c
		Source/ARM/tgamma.c
		Source/ARM/tgammaf.c
		Source/ARM/signgam.c
		# remquo / fdim / nextafter / ilogb / scalb / modf / frexp / round / ldexp
		Source/ARM/fdim.c
		Source/ARM/fdimf.c
		Source/ARM/s_frexp.c
		Source/ARM/s_frexpf.c
		Source/ARM/ilogb.c
		Source/ARM/ilogbf.c
		Source/ARM/s_ldexp.c
		Source/ARM/s_ldexpf.c
		Source/ARM/logb.c
		Source/ARM/logbf.c
		Source/ARM/s_modf.c
		Source/ARM/s_modff.c
		Source/ARM/nextafter.c
		Source/ARM/nextafterf.c
		Source/ARM/nexttoward.c
		Source/ARM/nexttowardf.c
		Source/ARM/remainder.c
		Source/ARM/remainderf.c
		Source/ARM/remquo.c
		Source/ARM/remquof.c
		# round / roundf now come from arm64_builtins.c (__builtin_round →
		# FRINTA, verified at clang -O2 to be a single hardware instruction).
		Source/ARM/scalb.c
		Source/ARM/scalbln.c
		Source/ARM/scalblnf.c
		# argument-reduction kernels
		Source/ARM/e_rem_pio2_freeBSD.c
		Source/ARM/e_rem_pio2f_freeBSD.c
		Source/ARM/k_rem_pio2_freeBSD.c
		Source/ARM/k_cos.c
		Source/ARM/k_cosf.c
		Source/ARM/k_sin.c
		Source/ARM/k_sinf.c
		Source/ARM/k_tan_freeBSD.c
		Source/ARM/k_tanf_freeBSD.c
		Source/ARM/k_exp.c
		Source/ARM/k_expf.c
		# misc / classification / fenv
		# fpclassify[f].c superseded by arm64_classify.c (__builtin_fpclassify).
		# fegetfltrounds.c superseded by the __fegetfltrounds entry in fenv.c.
		# fmaf.c superseded by arm64_builtins.c (__builtin_fmaf → FMADD).
		Source/ARM/math_errhandling.c
		Source/ARM/nan.c
		Source/ARM/fenv.c
		Source/ARM/complex.c
		Source/ARM/containsNothing.c
		# private libm-internal compiler-rt shim for complex multiply.
		# Hidden visibility so it doesn't pollute the public symbol table
		# (see comment in arm64_complex_helpers.c for the rationale).
		Source/ARM/arm64_complex_helpers.c
		# ARM64 hardware-accelerated wrappers (FSQRT, FRINT*, FCVT*, FMADD,
		# copysign SIMD) — each __builtin_* verified at -O2 to lower to
		# hardware. Self-recursing builtins (sin, exp, log, ...) are NOT here.
		Source/ARM/arm64_builtins.c
		# math.h classification family backings (___isnan, ___isinf, ...,
		# ___fpclassify variants) implemented via clang predicate builtins.
		Source/ARM/arm64_classify.c
		# Legacy BSD / SVID / Apple Classic <fp.h> wrappers (finite, matherr,
		# rinttol, roundtol, significand, __inf, __inff, __nan).
		Source/ARM/arm64_misc.c
		# ___Libm_version stamp.
		Source/ARM/version_info.c
)

if (LIBM_DUAL)
	# per slice, below
elseif (TARGET_i386 OR TARGET_x86_64)
	set(libm_sources ${libm_sources} ${libm_intel_sources})
elseif (TARGET_ARM64)
	set(libm_sources ${libm_sources} ${libm_arm_sources})
endif ()

# Gross hack to rename symbols in $fenv_access_off variants
set(CMAKE_AR "${CMAKE_CURRENT_SOURCE_DIR}/rename_wrapper")

if (LIBM_DUAL)
	set(DYLIB_INSTALL_NAME "/usr/lib/system/libsystem_m.dylib")
	# One thin object library per slice, each compiled for its own architecture only.
	set(libm_slices "")
	if (TARGET_i386)
		list(APPEND libm_slices ${APPLE_ARCH_32BIT})
	endif ()
	list(APPEND libm_slices ${APPLE_ARCH_64BIT_LIST})
	set(libm_dual_objects "")
	foreach (slice IN LISTS libm_slices)
		if (slice STREQUAL "i386")
			set(slice_only 32BIT_ONLY)
		else ()
			set(slice_only 64BIT_ONLY)
			set(DARLING_LIB_64BIT_ARCH ${slice})
		endif ()
		if (slice STREQUAL "x86_64" OR slice STREQUAL "i386")
			add_darling_object_library(system_m_obj_${slice} ${slice_only} ${libm_sources} ${libm_intel_sources})
			add_darling_object_library(system_m_extra_${slice} ${slice_only} Source/Intel/xmm_misc.c Source/Intel/xmm_log.c Source/Intel/fmaxfminfdim.S Source/Intel/nextafter.S Source/Intel/xmm_remainder.c Source/Intel/e_remquol.S)
			set_target_properties(system_m_extra_${slice} PROPERTIES COMPILE_FLAGS "-UBUILDING_FOR_CARBONCORE_LEGACY -O0 -ggdb -B ${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/misc/ -arch ${slice}")
			foreach (slice_target system_m_obj_${slice} system_m_extra_${slice})
				target_include_directories(${slice_target} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/Source/Intel)
				target_compile_definitions(${slice_target} PRIVATE movsxw=movsw)
				target_compile_options(${slice_target} PRIVATE "$<$<COMPILE_LANGUAGE:C>:-msse;-msse2;-msse3>")
			endforeach (slice_target)
			list(APPEND libm_dual_objects $<TARGET_OBJECTS:system_m_obj_${slice}> $<TARGET_OBJECTS:system_m_extra_${slice}>)
		elseif (slice STREQUAL "arm64")
			add_darling_object_library(system_m_obj_arm64 ${slice_only} ${libm_sources} ${libm_arm_sources})
			target_include_directories(system_m_obj_arm64 PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/Source/ARM)
			target_compile_definitions(system_m_obj_arm64 PRIVATE ARMLIBM_FENV_SUPPORT)
			list(APPEND libm_dual_objects $<TARGET_OBJECTS:system_m_obj_arm64>)
		else ()
			message(FATAL_ERROR "libm: no sources for the ${slice} slice")
		endif ()
		unset(DARLING_LIB_64BIT_ARCH)
	endforeach (slice)
	# The slice objects are thin, so each architecture's link skips the other's silently.
	set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -Wl,-no_arch_warnings")
	set(LIBM_ALIAS_FLAGS "-Xarch_arm64 -Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libm_arm_vfp.a.alias")
	foreach (slice IN LISTS libm_slices)
		if (slice STREQUAL "x86_64" OR slice STREQUAL "i386")
			set(LIBM_ALIAS_FLAGS "${LIBM_ALIAS_FLAGS} -Xarch_${slice} -Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libm_Intel.a.alias -Xarch_${slice} -Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libmathCommonIntel.alias")
		endif ()
	endforeach (slice)
	add_circular(system_m FAT
		OBJECTS
			${libm_dual_objects}
		SIBLINGS
			system_c
			compiler_rt
			system_dyld
		LINK_FLAGS
			"${LIBM_ALIAS_FLAGS}"
	)
else ()
	if (TARGET_i386 OR TARGET_x86_64)
		add_darling_object_library(system_m_extra Source/Intel/xmm_misc.c Source/Intel/xmm_log.c Source/Intel/fmaxfminfdim.S Source/Intel/nextafter.S Source/Intel/xmm_remainder.c Source/Intel/e_remquol.S)
		set_target_properties(system_m_extra PROPERTIES COMPILE_FLAGS "-UBUILDING_FOR_CARBONCORE_LEGACY -O0 -ggdb")
	else ()
		add_darling_object_library(system_m_extra Source/empty.c)
	endif ()
	make_fat(system_m_extra)

	set(DYLIB_INSTALL_NAME "/usr/lib/system/libsystem_m.dylib")
	if (TARGET_ARM64)
		set(LIBM_ALIAS_FLAGS "-Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libm_arm_vfp.a.alias")
	else ()
		set(LIBM_ALIAS_FLAGS "-Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libm_Intel.a.alias -Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libmathCommonIntel.alias")
	endif ()
	add_circular(system_m FAT
		SOURCES
			${libm_sources}
		OBJECTS
			$<TARGET_OBJECTS:system_m_extra>
		SIBLINGS
			system_c
			compiler_rt
			system_dyld
		LINK_FLAGS
			"${LIBM_ALIAS_FLAGS}"
	)
	#set_property(TARGET system_m APPEND_STRING PROPERTY LINK_FLAGS
	#	"-Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libm_Intel.a.alias -Wl,-alias_list,${CMAKE_CURRENT_SOURCE_DIR}/Exports/libmathCommonIntel.alias")
	#target_link_libraries(system_m)
	#make_fat(system_m)
endif ()

install(TARGETS system_m DESTINATION libexec/darling/usr/lib/system)

set(CMAKE_AR "${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/ar/${APPLE_TARGET_TRIPLET_PRIMARY}-ar")
set(CMAKE_RANLIB "${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/ar/${APPLE_TARGET_TRIPLET_PRIMARY}-ranlib")
if (LIBM_DUAL)
	# A static archive cannot mix architectures: one archive per slice, joined with lipo.
	foreach (slice IN LISTS libm_slices)
		set(libm_slice_objects $<TARGET_OBJECTS:system_m_obj_${slice}>)
		if (TARGET system_m_extra_${slice})
			list(APPEND libm_slice_objects $<TARGET_OBJECTS:system_m_extra_${slice}>)
		endif ()
		if (slice STREQUAL "i386")
			add_darling_static_library(system_m_static_${slice} 32BIT_ONLY SOURCES ${libm_slice_objects})
		else ()
			set(DARLING_LIB_64BIT_ARCH ${slice})
			add_darling_static_library(system_m_static_${slice} 64BIT_ONLY SOURCES ${libm_slice_objects})
			unset(DARLING_LIB_64BIT_ARCH)
		endif ()
	endforeach (slice)
	darling_lipo_static_library_slices(system_m_static ${libm_slices})
else ()
	add_darling_static_library(system_m_static SOURCES ${libm_sources} $<TARGET_OBJECTS:system_m_extra>)
	make_fat(system_m_static)
endif ()

# Host-side check of the long double signbit helper in the SDK math.h
add_test(NAME libm_signbit_header
	COMMAND ${CMAKE_COMMAND}
		-DCOMPILER=${CMAKE_C_COMPILER}
		-DSDK=${CMAKE_SOURCE_DIR}/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
		-DPROBE=${CMAKE_SOURCE_DIR}/tests/libm/signbit_probe.c
		-DWORK_DIR=${CMAKE_CURRENT_BINARY_DIR}/signbit_header
		-P ${CMAKE_SOURCE_DIR}/tests/libm/signbit_header.cmake
)
