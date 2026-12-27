# The same source for Mac Catalyst, linked with the SwiftUI of /System/iOSSupport: a Mac Catalyst process looks up every
# system path there first. It has a directory of its own, because the files of a build are named after the module.
set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")
set(DARLING_LIB_64BIT_ONLY TRUE)

add_darling_swift_object(_AppIntents_SwiftUI
	SOURCES ${appintents_swiftui_source}
	MODULES AppIntents SwiftUI Foundation
	MODULE_SUBDIR iOSSupport
	# No autolinking: it would add the macOS SwiftUI.
	FLAGS ${swiftui_flags} -disable-cross-import-overlays -enable-library-evolution
		-Xfrontend -disable-all-autolinking -Xfrontend -disable-force-load-symbols)

add_framework(_AppIntents_SwiftUI
	IOSSUPPORT
	TARGET_NAME _AppIntents_SwiftUI_iOSSupport
	CURRENT_VERSION
	VERSION A
	SOURCES
		${_AppIntents_SwiftUI_OBJECT}
	RESOURCES
		Info.plist ${CMAKE_CURRENT_SOURCE_DIR}/../Info.plist
	DEPENDENCIES
		UIKitCore
		system
		objc
		Foundation
)
set_target_properties(_AppIntents_SwiftUI_iOSSupport PROPERTIES LINKER_LANGUAGE C)
set_property(TARGET _AppIntents_SwiftUI_iOSSupport APPEND_STRING PROPERTY LINK_FLAGS
	" -mmacosx-version-min=${DARLING_SWIFT_DEPLOYMENT_TARGET} \"-Wl,-L,${CMAKE_BINARY_DIR}/src/external/swift\" \"-Wl,-L,${DARLING_SWIFT_SOURCE_DIR}\"")
# Where the linker finds the libraries that SwiftUI re-exports.
get_target_property(swiftui_link_options swiftSwiftUI INTERFACE_LINK_OPTIONS)
if (swiftui_link_options)
	target_link_options(_AppIntents_SwiftUI_iOSSupport PRIVATE ${swiftui_link_options})
endif()
target_link_libraries(_AppIntents_SwiftUI_iOSSupport PRIVATE "${DARLING_SWIFT_SOURCE_DIR}/libswiftCore.dylib"
	swiftAppIntents swiftSwiftUI_iOSSupport swiftFoundation)
add_dependencies(_AppIntents_SwiftUI_iOSSupport swiftAppIntents swiftSwiftUI_iOSSupport swiftFoundation)
