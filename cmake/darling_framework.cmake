include(CMakeParseArguments)
include(darling_lib)
include(swift_dylib_map)
include(darling_open_source_sdk)
include(InstallSymlink)

define_property(TARGET PROPERTY DYLIB_INSTALL_NAME BRIEF_DOCS "Stores the DYLIB_INSTALL_NAME of the framework's main binary"
	FULL_DOCS "Used to make reexporting child frameworks less painful.")

function(add_framework name)
	cmake_parse_arguments(FRAMEWORK "CURRENT_VERSION;FAT;PRIVATE;IOSSUPPORT;IOSSUPPORT_ALIAS;CIRCULAR;NO_INSTALL" "VERSION;LINK_FLAGS;PARENT;PARENT_VERSION;TARGET_NAME;PARENT_COMPONENT;PARENT_DIR"
		"SOURCES;DEPENDENCIES;CIRCULAR_DEPENDENCIES;RESOURCES;UPWARD_DEPENDENCIES;OBJECTS;STRONG_DEPENDENCIES" ${ARGN})

	if (FRAMEWORK_NO_INSTALL)
		set(EXCLUDE_FROM_ALL_ARG "EXCLUDE_FROM_ALL")
	else()
		set(EXCLUDE_FROM_ALL_ARG "")
	endif()

	if (DEFINED FRAMEWORK_TARGET_NAME)
		set(my_name "${FRAMEWORK_TARGET_NAME}")
	elseif (FRAMEWORK_CURRENT_VERSION)
		set(my_name "${name}")
	else()
		set(my_name "${name}_${FRAMEWORK_VERSION}")
	endif()

	if (FRAMEWORK_PRIVATE)
		set(dir_name "PrivateFrameworks")
	else (FRAMEWORK_PRIVATE)
		set(dir_name "Frameworks")
	endif (FRAMEWORK_PRIVATE)

	if (FRAMEWORK_IOSSUPPORT)
		set(sys_library_dir "System/iOSSupport/System/Library")
	else (FRAMEWORK_IOSSUPPORT)
		set(sys_library_dir "System/Library")
	endif (FRAMEWORK_IOSSUPPORT)

	set(root_dir "/${sys_library_dir}/${dir_name}")

	if (FRAMEWORK_PARENT_DIR)
		set(root_dir "${FRAMEWORK_PARENT_DIR}")
	endif()

	if (NOT (root_dir MATCHES "^/"))
		set(root_dir "/${root_dir}")
	endif()

	if(DEFINED FRAMEWORK_PARENT)
		if(NOT DEFINED FRAMEWORK_PARENT_VERSION)
			# 99% of the time it's version A
			set(FRAMEWORK_PARENT_VERSION "A")
		endif(NOT DEFINED FRAMEWORK_PARENT_VERSION)
		if (DEFINED FRAMEWORK_PARENT_COMPONENT)
			set(COMPONENT_ARG COMPONENT "${FRAMEWORK_PARENT_COMPONENT}")
		else()
			set(COMPONENT_ARG "")
		endif()
		InstallSymlink(Versions/Current/Frameworks
			"${CMAKE_INSTALL_PREFIX}/libexec/darling${root_dir}/${FRAMEWORK_PARENT}.framework/Frameworks"
			${EXCLUDE_FROM_ALL_ARG} ${COMPONENT_ARG})
		set(root_dir "${root_dir}/${FRAMEWORK_PARENT}.framework/Versions/${FRAMEWORK_PARENT_VERSION}/Frameworks")
	endif(DEFINED FRAMEWORK_PARENT)

	set(DYLIB_INSTALL_NAME "${root_dir}/${name}.framework/Versions/${FRAMEWORK_VERSION}/${name}")

	if (FRAMEWORK_CIRCULAR OR FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
		if (FRAMEWORK_FAT)
			set (FRAMEWORK_FAT_ARG FAT)
		else (FRAMEWORK_FAT)
			set (FRAMEWORK_FAT_ARG)
		endif (FRAMEWORK_FAT)
		add_circular(${my_name}
			${FRAMEWORK_FAT_ARG}
			SOURCES ${FRAMEWORK_SOURCES}
			SIBLINGS ${FRAMEWORK_CIRCULAR_DEPENDENCIES}
			UPWARD ${FRAMEWORK_UPWARD_DEPENDENCIES}
			OBJECTS ${FRAMEWORK_OBJECTS}
			STRONG_DEPENDENCIES ${FRAMEWORK_STRONG_DEPENDENCIES}
		)

	else (FRAMEWORK_CIRCULAR OR FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
		add_darling_library(${my_name} SHARED ${FRAMEWORK_SOURCES} ${FRAMEWORK_OBJECTS})
		target_link_libraries(${my_name} PRIVATE ${FRAMEWORK_STRONG_DEPENDENCIES})

		if (FRAMEWORK_FAT)
			make_fat(${my_name})
		endif (FRAMEWORK_FAT)

	endif (FRAMEWORK_CIRCULAR OR FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
	
	set_property(TARGET ${my_name} PROPERTY DYLIB_INSTALL_NAME ${DYLIB_INSTALL_NAME})

	if (FRAMEWORK_CURRENT_VERSION AND NOT DEFINED FRAMEWORK_TARGET_NAME)
		add_library("${name}_${FRAMEWORK_VERSION}" ALIAS "${name}")
	endif()

	set_target_properties(${my_name} PROPERTIES
				OUTPUT_NAME "${name}"
		        SUFFIX ""
				PREFIX "")

	if (FRAMEWORK_DEPENDENCIES)
		target_link_libraries(${my_name} PRIVATE ${FRAMEWORK_DEPENDENCIES})
	endif (FRAMEWORK_DEPENDENCIES)

	if (FRAMEWORK_LINK_FLAGS)
		set_property(TARGET ${my_name} APPEND_STRING PROPERTY LINK_FLAGS " ${FRAMEWORK_LINK_FLAGS}")
	endif (FRAMEWORK_LINK_FLAGS)

	add_swift_dylib_map(${my_name})

	install(TARGETS ${my_name} DESTINATION "libexec/darling${root_dir}/${name}.framework/Versions/${FRAMEWORK_VERSION}/" ${EXCLUDE_FROM_ALL_ARG})

	if (FRAMEWORK_RESOURCES)
		if (FRAMEWORK_CURRENT_VERSION)
			InstallSymlink("Versions/Current/Resources" "${CMAKE_INSTALL_PREFIX}/libexec/darling${root_dir}/${name}.framework/Resources" ${EXCLUDE_FROM_ALL_ARG})
		endif (FRAMEWORK_CURRENT_VERSION)
		while (FRAMEWORK_RESOURCES)
			list(GET FRAMEWORK_RESOURCES 0 res_install_path)
			list(GET FRAMEWORK_RESOURCES 1 res_source_path)
			get_filename_component(res_install_dir ${res_install_path} DIRECTORY)
			get_filename_component(res_install_name ${res_install_path} NAME)
			install(FILES ${res_source_path}
				DESTINATION libexec/darling${root_dir}/${name}.framework/Versions/${FRAMEWORK_VERSION}/Resources/${res_install_dir}
				RENAME ${res_install_name} ${EXCLUDE_FROM_ALL_ARG})
			list(REMOVE_AT FRAMEWORK_RESOURCES 0 1)
		endwhile (FRAMEWORK_RESOURCES)
	endif()

	if (FRAMEWORK_CURRENT_VERSION)
		InstallSymlink(${FRAMEWORK_VERSION} "${CMAKE_INSTALL_PREFIX}/libexec/darling${root_dir}/${name}.framework/Versions/Current" ${EXCLUDE_FROM_ALL_ARG})
		InstallSymlink("Versions/Current/${name}" "${CMAKE_INSTALL_PREFIX}/libexec/darling${root_dir}/${name}.framework/${name}" ${EXCLUDE_FROM_ALL_ARG})
	endif()

	# Catalyst binaries hardcode /System/iOSSupport/... in their load commands, so
	# a framework shared with AppKit apps must be reachable at both paths.
	# IOSSUPPORT above *moves* the install; this aliases it, leaving it in place.
	if (FRAMEWORK_IOSSUPPORT_ALIAS)
		if (FRAMEWORK_IOSSUPPORT)
			message(FATAL_ERROR "${name}: IOSSUPPORT_ALIAS aliases the default install root into /System/iOSSupport, so it is meaningless with IOSSUPPORT, which moves the install there instead")
		endif()
		set(alias_dir "${CMAKE_INSTALL_PREFIX}/libexec/darling/System/iOSSupport/System/Library/${dir_name}")
		file(RELATIVE_PATH alias_target
			"${alias_dir}"
			"${CMAKE_INSTALL_PREFIX}/libexec/darling${root_dir}/${name}.framework")
		InstallSymlink("${alias_target}" "${alias_dir}/${name}.framework" ${EXCLUDE_FROM_ALL_ARG})
	endif()
endfunction(add_framework)

# Joins the per-architecture slices of a separated framework into one file with lipo.
# archs: the slices in order; the target of the last one runs lipo and the imported
# target `<name><suffix>` points at the result. suffix is "" or "_firstpass".
function(darling_lipo_framework_slices my_name suffix)
	set(archs ${ARGN})
	list(LENGTH archs arch_count)
	list(GET archs -1 last_arch)
	set(lipo_inputs "")
	foreach (a IN LISTS archs)
		if (arch_count EQUAL 1)
			list(APPEND lipo_inputs -arch ${a} $<TARGET_FILE:${my_name}_${a}${suffix}>)
		else ()
			list(APPEND lipo_inputs $<TARGET_FILE:${my_name}_${a}${suffix}>)
			if (NOT a STREQUAL last_arch)
				add_dependencies(${my_name}_${last_arch}${suffix} ${my_name}_${a}${suffix})
			endif (NOT a STREQUAL last_arch)
		endif ()
	endforeach (a)
	add_custom_command(TARGET ${my_name}_${last_arch}${suffix} POST_BUILD
		COMMAND ${CMAKE_BINARY_DIR}/src/external/cctools-port/cctools/misc/lipo
			${lipo_inputs}
			-create
			-output
			${CMAKE_CURRENT_BINARY_DIR}/${my_name}${suffix}
		COMMENT "Running lipo to create ${my_name}${suffix}"
		BYPRODUCTS ${CMAKE_CURRENT_BINARY_DIR}/${my_name}${suffix}
	)
	add_library(${my_name}${suffix} SHARED IMPORTED GLOBAL)
	set_target_properties(${my_name}${suffix} PROPERTIES
		SUFFIX ""
		PREFIX ""
		IMPORTED_LOCATION ${CMAKE_CURRENT_BINARY_DIR}/${my_name}${suffix}
	)
	add_dependencies(${my_name}${suffix} ${my_name}_${last_arch}${suffix})
endfunction(darling_lipo_framework_slices)

function(add_separated_framework name)
	cmake_parse_arguments(FRAMEWORK "CURRENT_VERSION;PRIVATE;IOSSUPPORT" "VERSION;LINK_FLAGS" "SOURCES;ARCHS;DEPENDENCIES;CIRCULAR_DEPENDENCIES;UPWARD_DEPENDENCIES;OBJECTS;STRONG_DEPENDENCIES;RESOURCES" ${ARGN})
	if (FRAMEWORK_CURRENT_VERSION)
		set(my_name "${name}")
	else (FRAMEWORK_CURRENT_VERSION)
		set(my_name "${name}_${FRAMEWORK_VERSION}")
	endif (FRAMEWORK_CURRENT_VERSION)

	if (FRAMEWORK_PRIVATE)
		set(dir_name "PrivateFrameworks")
	else (FRAMEWORK_PRIVATE)
		set(dir_name "Frameworks")
	endif (FRAMEWORK_PRIVATE)

	if (FRAMEWORK_IOSSUPPORT)
		set(sys_library_dir "System/iOSSupport/System/Library")
	else (FRAMEWORK_IOSSUPPORT)
		set(sys_library_dir "System/Library")
	endif (FRAMEWORK_IOSSUPPORT)

	set(DYLIB_INSTALL_NAME "/${sys_library_dir}/${dir_name}/${name}.framework/Versions/${FRAMEWORK_VERSION}/${name}")

	# reduce unnecessary recompilation by creating a single object library
	# `add_darling_object_library` automatically adds arch flags based on the same variables we use, so this works fine
	add_darling_object_library(${my_name}_obj ${FRAMEWORK_SOURCES})

	if (BUILD_TARGET_32BIT)
		set(DARLING_LIB_32BIT_ONLY TRUE)
		if (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
			add_circular(${my_name}_${APPLE_ARCH_32BIT}
				SIBLINGS ${FRAMEWORK_CIRCULAR_DEPENDENCIES}
				UPWARD ${FRAMEWORK_UPWARD_DEPENDENCIES}
				OBJECTS $<TARGET_OBJECTS:${my_name}_obj> ${FRAMEWORK_OBJECTS}
				STRONG_DEPENDENCIES ${FRAMEWORK_STRONG_DEPENDENCIES}
			)
		else (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
			add_darling_library(${my_name}_${APPLE_ARCH_32BIT} $<TARGET_OBJECTS:${my_name}_obj> ${FRAMEWORK_OBJECTS})
			target_link_libraries(${my_name}_${APPLE_ARCH_32BIT} PRIVATE ${FRAMEWORK_STRONG_DEPENDENCIES})
		endif (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
		set(DARLING_LIB_32BIT_ONLY FALSE)
		set_target_properties(${my_name}_${APPLE_ARCH_32BIT} PROPERTIES
					OUTPUT_NAME "${name}_${APPLE_ARCH_32BIT}"
							SUFFIX ""
					PREFIX ""
					ADHOC_CODESIGN_IDENTIFIER "${name}")
		set_property(TARGET ${my_name}_${APPLE_ARCH_32BIT} APPEND_STRING PROPERTY
			COMPILE_FLAGS " -arch ${APPLE_ARCH_32BIT}")
		 set_property(TARGET ${my_name}_${APPLE_ARCH_32BIT} APPEND_STRING PROPERTY
				LINK_FLAGS " -arch ${APPLE_ARCH_32BIT}")
		if (NOT FRAMEWORK_CURRENT_VERSION)
			add_library("${my_name}_${APPLE_ARCH_32BIT}" ALIAS "${name}_${APPLE_ARCH_32BIT}")
		endif (NOT FRAMEWORK_CURRENT_VERSION)

		if (FRAMEWORK_DEPENDENCIES)
		  target_link_libraries(${my_name}_${APPLE_ARCH_32BIT} PRIVATE ${FRAMEWORK_DEPENDENCIES})
		endif (FRAMEWORK_DEPENDENCIES)

		if (FRAMEWORK_LINK_FLAGS)
			set_property(TARGET ${my_name}_${APPLE_ARCH_32BIT} APPEND_STRING PROPERTY LINK_FLAGS " ${FRAMEWORK_LINK_FLAGS}")
		endif (FRAMEWORK_LINK_FLAGS)
		add_swift_dylib_map(${my_name}_${APPLE_ARCH_32BIT})
	endif (BUILD_TARGET_32BIT)

	if (BUILD_TARGET_64BIT)
		# One thin target per 64-bit architecture, so per-architecture link flags (e.g. the
		# reexport lists in CoreFoundation and Foundation) apply to the right slice only.
		foreach (arch64 IN LISTS APPLE_ARCH_64BIT_LIST)
			set(DARLING_LIB_64BIT_ONLY TRUE)
			set(DARLING_LIB_64BIT_ARCH ${arch64})
			if (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
				add_circular(${my_name}_${arch64}
					SIBLINGS ${FRAMEWORK_CIRCULAR_DEPENDENCIES}
					UPWARD ${FRAMEWORK_UPWARD_DEPENDENCIES}
					OBJECTS $<TARGET_OBJECTS:${my_name}_obj> ${FRAMEWORK_OBJECTS}
					STRONG_DEPENDENCIES ${FRAMEWORK_STRONG_DEPENDENCIES}
				)
			else (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
				add_darling_library(${my_name}_${arch64} $<TARGET_OBJECTS:${my_name}_obj> ${FRAMEWORK_OBJECTS})
				target_link_libraries(${my_name}_${arch64} PRIVATE ${FRAMEWORK_STRONG_DEPENDENCIES})
			endif (FRAMEWORK_CIRCULAR_DEPENDENCIES OR FRAMEWORK_UPWARD_DEPENDENCIES)
			set(DARLING_LIB_64BIT_ONLY FALSE)
			unset(DARLING_LIB_64BIT_ARCH)
			set_target_properties(${my_name}_${arch64} PROPERTIES
						OUTPUT_NAME "${name}_${arch64}"
								SUFFIX ""
						PREFIX ""
						ADHOC_CODESIGN_IDENTIFIER "${name}")
			if (NOT FRAMEWORK_CURRENT_VERSION)
				add_library("${my_name}_${arch64}" ALIAS "${name}_${arch64}")
			endif (NOT FRAMEWORK_CURRENT_VERSION)

			if (FRAMEWORK_DEPENDENCIES)
			  target_link_libraries(${my_name}_${arch64} PRIVATE ${FRAMEWORK_DEPENDENCIES})
			endif (FRAMEWORK_DEPENDENCIES)

			if (FRAMEWORK_LINK_FLAGS)
				set_property(TARGET ${my_name}_${arch64} APPEND_STRING PROPERTY LINK_FLAGS " ${FRAMEWORK_LINK_FLAGS}")
			endif (FRAMEWORK_LINK_FLAGS)
			add_swift_dylib_map(${my_name}_${arch64})
		endforeach (arch64)
	endif (BUILD_TARGET_64BIT)

	set(framework_archs "")
	if (BUILD_TARGET_32BIT)
		list(APPEND framework_archs ${APPLE_ARCH_32BIT})
	endif (BUILD_TARGET_32BIT)
	if (BUILD_TARGET_64BIT)
		list(APPEND framework_archs ${APPLE_ARCH_64BIT_LIST})
	endif (BUILD_TARGET_64BIT)

	if (framework_archs)
		if (FRAMEWORK_CIRCULAR_DEPENDENCIES)
			darling_lipo_framework_slices(${my_name} "_firstpass" ${framework_archs})
		endif (FRAMEWORK_CIRCULAR_DEPENDENCIES)
		darling_lipo_framework_slices(${my_name} "" ${framework_archs})
	endif (framework_archs)

	install(FILES ${CMAKE_CURRENT_BINARY_DIR}/${my_name} DESTINATION "libexec/darling/${sys_library_dir}/${dir_name}/${name}.framework/Versions/${FRAMEWORK_VERSION}/")

	if (FRAMEWORK_RESOURCES)
		if (FRAMEWORK_CURRENT_VERSION)
			InstallSymlink("Versions/Current/Resources" "${CMAKE_INSTALL_PREFIX}/libexec/darling/${sys_library_dir}/${dir_name}/${name}.framework/Resources")
		endif (FRAMEWORK_CURRENT_VERSION)
		while (FRAMEWORK_RESOURCES)
			list(GET FRAMEWORK_RESOURCES 0 res_install_path)
			list(GET FRAMEWORK_RESOURCES 1 res_source_path)
			get_filename_component(res_install_dir ${res_install_path} DIRECTORY)
			get_filename_component(res_install_name ${res_install_path} NAME)
			install(FILES ${res_source_path}
				DESTINATION libexec/darling/${sys_library_dir}/${dir_name}/${name}.framework/Versions/${FRAMEWORK_VERSION}/Resources/${res_install_dir}
				RENAME ${res_install_name})
			list(REMOVE_AT FRAMEWORK_RESOURCES 0 1)
		endwhile (FRAMEWORK_RESOURCES)
	endif (FRAMEWORK_RESOURCES)

	if (FRAMEWORK_CURRENT_VERSION)
		InstallSymlink(${FRAMEWORK_VERSION} "${CMAKE_INSTALL_PREFIX}/libexec/darling/${sys_library_dir}/${dir_name}/${name}.framework/Versions/Current")
		InstallSymlink("Versions/Current/${name}" "${CMAKE_INSTALL_PREFIX}/libexec/darling/${sys_library_dir}/${dir_name}/${name}.framework/${name}")
	endif (FRAMEWORK_CURRENT_VERSION)
endfunction(add_separated_framework)
