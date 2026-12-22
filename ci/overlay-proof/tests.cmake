# CI proof only. Compiles and links the darling-swift overlay tests against the built tree; nothing is run.
# Loaded with -DCMAKE_PROJECT_darling-src_INCLUDE=<this file>; target overlay_tests.

function(overlay_proof_tests)
	set(swift_dir "${CMAKE_SOURCE_DIR}/src/external/swift")
	set(swift_bin "${CMAKE_BINARY_DIR}/src/external/swift")
	set(out "${CMAKE_CURRENT_BINARY_DIR}/overlay-tests")
	file(MAKE_DIRECTORY "${out}")

	get_property(targets DIRECTORY "${swift_dir}" PROPERTY BUILDSYSTEM_TARGETS)
	set(swift_libs)
	foreach(target IN LISTS targets)
		get_target_property(type ${target} TYPE)
		if (target MATCHES "^swift" AND type STREQUAL "SHARED_LIBRARY")
			list(APPEND swift_libs ${target})
		endif()
	endforeach()

	_darling_swift_resource_dir(resource_dir)
	set(exes)
	# <test file under overlays/tests>:<overlay it covers>
	foreach(entry avfoundation:AVFoundation cloudkit:CloudKit contacts:Contacts corelocation:CoreLocation
			cryptotokenkit:CryptoTokenKit glkit:GLKit mapkit:MapKit metalkit:MetalKit opencl:OpenCL photos:Photos
			safariservices:SafariServices
			spritekit:SpriteKit vision:Vision scenekit:SceneKit scenekit_geometry:SceneKit
			scenekit_bounding_volume:SceneKit network_establishment_report:Network
			network_data_transfer_report:Network)
		string(REPLACE ":" ";" entry "${entry}")
		list(GET entry 0 test)
		list(GET entry 1 module)
		set(source "${swift_dir}/overlays/tests/${test}.swift")
		if (NOT TARGET swift${module})
			message(FATAL_ERROR "overlay proof: no target swift${module}, so ${module} is not built from source")
		endif()
		if (NOT EXISTS "${source}")
			message(FATAL_ERROR "overlay proof: ${source} is missing")
		endif()

		set(archs ${DARLING_ARCHS_64BIT})
		foreach(arch IN LISTS archs)
			set(object_${arch} "${out}/${test}.${arch}.o")
			add_custom_command(
				OUTPUT "${object_${arch}}"
				COMMAND "${SWIFT_COMPILER}" -frontend -c "${source}"
					-target "${arch}-apple-macosx${DARLING_SWIFT_DEPLOYMENT_TARGET}"
					-sdk "${DARLING_SWIFT_SDK}" -resource-dir "${resource_dir}"
					-I "${DARLING_SWIFT_MODULE_DIR}/${arch}" -I "${swift_dir}/stdlib-modules"
					-module-cache-path "${DARLING_SWIFT_MODULE_CACHE}"
					-swift-version 5 -module-name "overlay_test_${test}"
					-Xcc "-fmodule-map-file=${swift_dir}/overlays/shims/overlay-shims.modulemap"
					${DARLING_SWIFT_SDK_SUBFRAMEWORKS}
					-plugin-path "${SWIFT_TOOLCHAIN_USR}/lib/swift/host/plugins"
					-o "${object_${arch}}"
				DEPENDS "${source}" ${swift_libs}
				COMMENT "Compiling the overlay test ${test} for ${arch}"
				VERBATIM)
		endforeach()
		_darling_swift_fat_objects("overlay_test_${test}" objects object ${archs})
		set_source_files_properties(${objects} PROPERTIES EXTERNAL_OBJECT TRUE GENERATED TRUE)

		set(exe overlay_test_${test})
		add_darling_executable(${exe} ${objects})
		set_target_properties(${exe} PROPERTIES LINKER_LANGUAGE C EXCLUDE_FROM_ALL TRUE)
		set_property(TARGET ${exe} APPEND_STRING PROPERTY LINK_FLAGS
			" -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} -Wl,-L,${swift_bin} -Wl,-L,${swift_dir}")

		# The overlays and frameworks the test imports by name.
		file(STRINGS "${source}" imports REGEX "^import +[A-Za-z_]+")
		set(libs)
		foreach(line IN LISTS imports)
			string(REGEX REPLACE "^import +([A-Za-z_]+).*" "\\1" name "${line}")
			foreach(candidate swift${name} swiftMarker${name} ${name})
				if (TARGET ${candidate})
					list(APPEND libs ${candidate})
				endif()
			endforeach()
		endforeach()
		target_link_libraries(${exe} system objc "${swift_dir}/libswiftCore.dylib" swift${module} ${libs} Foundation CoreFoundation)
		add_dependencies(${exe} crt1.10.6)
		list(APPEND exes ${exe})
	endforeach()

	add_custom_target(overlay_tests)
	add_dependencies(overlay_tests ${exes})
endfunction()

cmake_language(DEFER CALL overlay_proof_tests)
