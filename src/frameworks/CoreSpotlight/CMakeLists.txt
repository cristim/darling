project(CoreSpotlight)

remove_sdk_framework(CoreSpotlight)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "2418.6.3")

set(FRAMEWORK_VERSION "A")

generate_sdk_framework(CoreSpotlight
    VERSION ${FRAMEWORK_VERSION}
    HEADER "include/CoreSpotlight"
)

add_framework(CoreSpotlight
    FAT
    CURRENT_VERSION
    VERSION ${FRAMEWORK_VERSION}

    SOURCES
        src/CoreSpotlightConstants.m

    DEPENDENCIES
        system
        objc
        Foundation
)
