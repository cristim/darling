#ifndef AT_AAC_COOKIE_H
#define AT_AAC_COOKIE_H
#include <stddef.h>
#include <stdint.h>

// An AAC magic cookie is an ES descriptor, optionally preceded by the version and flags of the esds box,
// or a bare AudioSpecificConfig. Narrows the range to the AudioSpecificConfig; a range in which none is
// found is left as it is.
__attribute__((visibility("hidden"))) void unwrapAACCookie(const uint8_t*& data, size_t& size);

#endif
