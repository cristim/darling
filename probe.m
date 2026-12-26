// Says only which segment an exported symbol lives in (dladdr + getsegmentdata). Never reads the symbol's bytes.
#include <dlfcn.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <stdint.h>
#include <stdio.h>
int main(int argc, char **argv)
{
    if (argc != 3 || !dlopen(argv[1], RTLD_NOW)) return 2;
    void *p = dlsym(RTLD_DEFAULT, argv[2]);
    Dl_info i;
    if (!p || !dladdr(p, &i)) { printf("NOSYM %s\n", argv[2]); return 3; }
    unsigned long n = 0;
    uint8_t *t = getsegmentdata((const struct mach_header_64 *)i.dli_fbase, "__TEXT", &n);
    printf("SEG %s inText=%d\n", argv[2], t && (uint8_t *)p >= t && (uint8_t *)p < t + n);
    return 0;
}
