// CFLAGS: -framework CoreFoundation -framework CoreMedia
// Private CoreMedia byte stream names that programs link to.
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>

extern const CFStringRef kCMByteStreamNotification_AvailableLengthChanged;
extern const CFStringRef kCMByteStreamProperty_AvailableLength;
extern const CFStringRef kCMByteStreamProperty_EntireLength;
extern const CFStringRef kCMByteStreamProperty_EntireLengthAvailableOnDemand;
extern const CFStringRef kCMByteStreamProperty_ThroughputStatistics;
extern const CFStringRef kCMByteStreamProperty_URL;

int main(void) {
    const struct { CFStringRef name, value; } names[] = {
        {kCMByteStreamNotification_AvailableLengthChanged, CFSTR("AvailableLengthChanged")},
        {kCMByteStreamProperty_AvailableLength, CFSTR("FBS_AvailableLength")},
        {kCMByteStreamProperty_EntireLength, CFSTR("FBS_EntireLength")},
        {kCMByteStreamProperty_EntireLengthAvailableOnDemand, CFSTR("FBS_EntireLengthAvailableOnDemand")},
        {kCMByteStreamProperty_ThroughputStatistics, CFSTR("FBS_NetworkStats")},
        {kCMByteStreamProperty_URL, CFSTR("FBS_URL")},
    };
    for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
        if (!CFEqual(names[i].name, names[i].value)) {
            fprintf(stderr, "FAIL: byte stream name %zu differs\n", i);
            return 1;
        }
    }
    puts("PASS");
    return 0;
}
