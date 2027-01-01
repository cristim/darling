/* The largest version set number that dyld says this program's SDK, and its minimum OS, reach.
 * Names and types as in Darling's dyld_priv.h. Prints numbers only. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>

typedef struct { uint32_t platform; uint32_t version; } dyld_build_version_t;
extern bool dyld_program_sdk_at_least(dyld_build_version_t version);
extern bool dyld_program_minos_at_least(dyld_build_version_t version);

static uint32_t largest(bool (*atLeast)(dyld_build_version_t)) {
    uint64_t low = 0, high = 0xffffffffu;
    while (low < high) {
        uint64_t middle = low + (high - low + 1) / 2;
        if (atLeast((dyld_build_version_t){0xffffffffu, (uint32_t)middle})) low = middle;
        else high = middle - 1;
    }
    return (uint32_t)low;
}

int main(void) {
    printf("sdkset=0x%08x minset=0x%08x\n", largest(dyld_program_sdk_at_least), largest(dyld_program_minos_at_least));
    return 0;
}
