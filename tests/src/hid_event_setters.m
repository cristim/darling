// Runs the test of the IOKitUser submodule in the guest-test tool, which reads the flags below. Proof branch only.
// CFLAGS: -w -DPRIVATE -DDISPATCH_MACH_SPI=1 -DOS_CRASH_ENABLE_EXPERIMENTAL_LIBTRACE=1
// CFLAGS: -Isrc/external/IOKitUser -Isrc/external/IOKitUser/darling/include -Isrc/external/IOKitUser/internal-include
// CFLAGS: -Isrc/external/IOKitUser/hid.subproj -Iframework-include -Iframework-private-include -Isrc/external/lkm/include
// CFLAGS: -fconstant-cfstrings -fno-objc-constant-literals -Wno-error=implicit-function-declaration -Wno-error=int-conversion
// CFLAGS: -framework Foundation -framework CoreFoundation -framework IOKit
#import "../../src/external/IOKitUser/tests/hid-event-setters.m"
