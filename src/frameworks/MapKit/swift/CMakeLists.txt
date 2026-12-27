project(MapKitSwift)

# The Swift API that takes types of GeoToolbox. As on macOS, it is part of libswiftMapKit. That library is declared in
# src/external/swift, before GeoToolbox, so the object is added to it here. The rest of the library's module is there
# too: a source of this build finds this part in the module MapKitPlaces.
if (TARGET swiftMapKit AND TARGET swiftGeoToolbox)
	set(DARLING_SWIFT_STDLIB_MODULES "${DARLING_TOP_DIRECTORY}/src/external/swift/stdlib-modules")
	add_darling_swift_object(MapKitPlaces
		SOURCES MKMapItemRequest.swift
		MODULES CoreLocation Foundation GeoToolbox
		FLAGS -module-abi-name MapKit -enable-library-evolution
			# It becomes part of this library, so it must not ask the linker for it.
			-module-link-name swiftMapKit -disable-autolink-library swiftMapKit
			-Xcc -fmodule-map-file=${DARLING_TOP_DIRECTORY}/src/external/swift/overlays/shims/overlay-shims.modulemap
			-Xcc -fmodule-map-file=${CMAKE_CURRENT_SOURCE_DIR}/module.modulemap)
	add_custom_target(MapKitPlaces DEPENDS ${MapKitPlaces_OBJECT})
	add_dependencies(swiftMapKit MapKitPlaces swiftGeoToolbox)
	set_property(TARGET swiftMapKit APPEND PROPERTY LINK_DEPENDS ${MapKitPlaces_OBJECT})
	set_property(TARGET swiftMapKit APPEND_STRING PROPERTY LINK_FLAGS
		" \"${MapKitPlaces_OBJECT}\" \"$<TARGET_FILE:swiftGeoToolbox>\" -Wl,-L,\"${CMAKE_BINARY_DIR}/src/frameworks/GeoToolbox\"")
	darling_iossupport_swift_alias(libswiftMapKit.dylib)
endif()
