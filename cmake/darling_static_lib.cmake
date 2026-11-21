cmake_policy(SET CMP0069 NEW)
cmake_policy(SET CMP0063 NEW)

include(darling_lib)

function(add_darling_static_library name)
	cmake_parse_arguments(STATIC_LIB "FAT;64BIT_ONLY;32BIT_ONLY" "" "SOURCES" ${ARGN})

	set(CMAKE_AR "${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/ar/${APPLE_TARGET_TRIPLET_PRIMARY}-ar")
	set(CMAKE_RANLIB "${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/ar/${APPLE_TARGET_TRIPLET_PRIMARY}-ranlib")
	add_library(${name} STATIC ${STATIC_LIB_SOURCES})

	set_property(TARGET ${name} APPEND_STRING PROPERTY COMPILE_FLAGS " -B ${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/misc/")
	set_property(TARGET ${name} APPEND_STRING PROPERTY LINK_FLAGS " -B ${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/misc/")
	add_dependencies(${name} lipo)

	set(static_only_options "")
	if (STATIC_LIB_32BIT_ONLY)
		list(APPEND static_only_options ONLY_32BIT)
	endif (STATIC_LIB_32BIT_ONLY)
	if (STATIC_LIB_64BIT_ONLY)
		list(APPEND static_only_options ONLY_64BIT)
	endif (STATIC_LIB_64BIT_ONLY)
	darling_target_archs(static_archs ${static_only_options})
	if (static_archs)
		darling_arch_flags(static_arch_flags ${static_archs})
		set_property(TARGET ${name} APPEND_STRING PROPERTY COMPILE_FLAGS " ${static_arch_flags}")
	endif (static_archs)

	if (STATIC_LIB_FAT)
		make_fat(${name})
	endif (STATIC_LIB_FAT)

	add_dependencies(${name} ranlib ${APPLE_TARGET_TRIPLET_PRIMARY}-ar)
endfunction(add_darling_static_library)

# Joins the thin per-architecture archives <name>_<arch> (one per entry of ARGN) into the
# fat archive lib<name>.a and creates the imported static library <name> for it. A Mach-O
# archive cannot mix members of different architectures, so a library whose objects differ
# per architecture is built as one archive per architecture and joined here.
function(darling_lipo_static_library_slices name)
	set(thin_targets "")
	foreach (a IN LISTS ARGN)
		list(APPEND thin_targets ${name}_${a})
	endforeach (a)
	darling_lipo_slices(${name}
		OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/lib${name}.a
		TYPE STATIC
		TARGETS ${thin_targets}
		ARCHS ${ARGN}
		ROBUST)
endfunction(darling_lipo_static_library_slices)
