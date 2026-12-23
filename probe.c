/* own declarations only; linked against the nightly's libraries */
typedef const void *R; typedef unsigned long U; typedef struct { double w, h; } Size;
extern R CGColorSpaceCreateDeviceRGB(void); extern R CGBitmapContextCreate(void *, U, U, U, U, R, unsigned); extern R CGLayerCreateWithContext(R, Size, R);
extern R CGBitmapContextCreateImage(R); extern U CFGetTypeID(R), CGLayerGetTypeID(void), CGFontGetTypeID(void), CGColorSpaceGetTypeID(void), CGImageGetTypeID(void);
extern void CGImageRelease(R), CGLayerRelease(R), CGContextRelease(R), CGColorSpaceRelease(R);
extern int printf(const char *, ...), backtrace(void **, int); extern void backtrace_symbols_fd(void *const *, int, int), _exit(int); extern long write(int, const void *, U); extern void *signal(int, void (*)(int)); extern int atoi(const char *);
static void crash(int s) { void *b[60]; write(1, "CRASH\n", 6); backtrace_symbols_fd(b, backtrace(b, 60), 1); _exit(99); }
#define S(x) write(1, #x "\n", sizeof(#x)); x
int main(int c, char **v) {
	int skip = c > 1 ? atoi(v[1]) : 0; U a, b, d, e;
	signal(11, crash); signal(10, crash); signal(6, crash); signal(4, crash);
	S(R space = CGColorSpaceCreateDeviceRGB();) S(R ctx = CGBitmapContextCreate(0, 8, 8, 8, 0, space, 1);) S(R layer = CGLayerCreateWithContext(ctx, ((Size){4, 5}), 0);)
	S(R image = CGBitmapContextCreateImage(ctx);) S(a = CFGetTypeID(layer);) S(b = CGLayerGetTypeID();) S(d = CFGetTypeID(image);) S(e = CGImageGetTypeID();)
	printf("%lx %lx %lx %lx\n", a, b, d, e);
	if (skip != 1) { S(a = CGFontGetTypeID();) } S(b = CGColorSpaceGetTypeID();)
	S(CGImageRelease(image);) if (skip != 2) { S(CGLayerRelease(layer);) } S(CGContextRelease(ctx);) S(CGColorSpaceRelease(space);) S(return 0;)
}
