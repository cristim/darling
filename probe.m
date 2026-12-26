#include <CoreFoundation/CoreFoundation.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
static void str(CFTypeRef v, const char *k) { char b[256] = "(none)"; if (v && CFGetTypeID(v) == CFStringGetTypeID()) CFStringGetCString(v, b, sizeof b, kCFStringEncodingUTF8); printf("%s=%s\n", k, b); }
static void bundle(CFStringRef id) {
    CFBundleRef b = CFBundleGetBundleWithIdentifier(id); str(id, "lookup"); printf("found=%d\n", b != NULL); if (!b) return;
    CFStringRef keys[] = { CFSTR("CFBundleIdentifier"), CFSTR("CFBundleName"), CFSTR("CFBundleExecutable"), CFSTR("CFBundlePackageType"), CFSTR("CFBundleShortVersionString"), CFSTR("CFBundleVersion"), CFSTR("CFBundleInfoDictionaryVersion"), CFSTR("CFBundleSignature"), CFSTR("CFBundleDevelopmentRegion") };
    const char *n[] = { "Identifier", "Name", "Executable", "PackageType", "ShortVersion", "Version", "InfoVersion", "Signature", "Region" };
    for (int i = 0; i < 9; i++) str(CFBundleGetValueForInfoDictionaryKey(b, keys[i]), n[i]);
    CFURLRef u = CFBundleCopyBundleURL(b); CFStringRef p = CFURLCopyFileSystemPath(u, kCFURLPOSIXPathStyle); str(p, "path");
    printf("glClear=%d same=%d missing=%d\n", CFBundleGetFunctionPointerForName(b, CFSTR("glClear")) != NULL, CFBundleGetFunctionPointerForName(b, CFSTR("glClear")) == (void *)glClear, CFBundleGetFunctionPointerForName(b, CFSTR("glNoSuchThing")) != NULL);
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    printf("cgl=%p\n", (void *)CGLGetCurrentContext());
    bundle(CFSTR("com.apple.opengl")); bundle(CFSTR("com.apple.OpenGL"));
    size_t len = 0x4800000, mb = 1 << 20; char *brk0 = sbrk(0); printf("sbrk(0)=%p\n", brk0);
    char *hint = (char *)(((unsigned long)brk0 + mb - 1) & ~(mb - 1));
    char *bases[] = { hint, (char *)0x200000000, (char *)0x700000000000, (char *)&len };
    for (int j = 0; j < 4; j++) for (int i = 0; i < 4; i++) { char *want = (char *)((unsigned long)bases[j] & ~(mb - 1)) + i * mb; char *a = mmap(want, len, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0); printf("hint %p -> %p delta %ld\n", want, a, (long)(a - want)); if (a != MAP_FAILED) munmap(a, len); }
    // a hint inside a mapping that exists: the next free address above it, or somewhere else?
    char *busy = mmap(NULL, len, PROT_READ, MAP_ANON | MAP_PRIVATE, -1, 0); char *a = mmap(busy + mb, len, PROT_READ, MAP_ANON | MAP_PRIVATE, -1, 0); printf("busy %p hint %p -> %p delta %ld\n", busy, busy + mb, a, (long)(a - (busy + mb)));
    printf("DONE\n"); return 0;
}
