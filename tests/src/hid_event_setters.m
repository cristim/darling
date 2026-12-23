// Runs the test of the IOKitUser submodule in the guest-test tool, which reads the flags below. Proof branch only.
// CFLAGS: -w -DPRIVATE -DDISPATCH_MACH_SPI=1 -DAPPLE -DDARLING -DIOKIT -DPLATFORM_MacOSX -DOS_CRASH_ENABLE_EXPERIMENTAL_LIBTRACE=1 -Ibasic-headers -Iframework-include -Iframework-private-include -Isrc/external/lkm/include
// CFLAGS: -Isrc/external/IOKitUser -Isrc/external/IOKitUser/darling/include -Isrc/external/IOKitUser/internal-include -Isrc/external/IOKitUser/hid.subproj
// CFLAGS: -Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types
// CFLAGS: -framework Foundation -framework CoreFoundation -framework IOKit
#import "../../src/external/IOKitUser/tests/hid-event-setters.m"
