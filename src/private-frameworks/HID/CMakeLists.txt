project(HID)

remove_sdk_framework(HID
	PRIVATE
)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

set(FRAMEWORK_VERSION "A")

generate_sdk_framework(HID
	VERSION ${FRAMEWORK_VERSION}
	HEADER "include/HID"
	PRIVATE
)

# HID.tbd in the macOS SDK lists 64-bit targets only.
set(DARLING_LIB_64BIT_ONLY TRUE)

add_framework(HID
	CURRENT_VERSION
	PRIVATE
	VERSION ${FRAMEWORK_VERSION}

	SOURCES
		src/HID.m

	DEPENDENCIES
		system
		objc
		Foundation
)
