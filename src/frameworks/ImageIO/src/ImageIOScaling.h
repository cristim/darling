#import <Onyx2D/O2Image.h>
#include <CoreFoundation/CoreFoundation.h>

// Shared by the thumbnail code of CGImageSource.m and the destination option of CGImageDestination.m.

// The pixel limit a dictionary holds under `key`: a number of at least 1, else 0 (no limit).
__attribute__((visibility("hidden"))) size_t ImageIOPixelLimit(CFDictionaryRef options, CFStringRef key);

// A new image, drawn into an RGBA bitmap, whose longer side is at most `limit` pixels (0 or a limit not below the longer
// side keeps the size) and whose aspect ratio is kept. The caller releases it. NULL when the bitmap cannot be made.
__attribute__((visibility("hidden"))) O2ImageRef ImageIOCreateImageWithin(O2ImageRef image, size_t limit);
