// CFLAGS: -framework CoreFoundation -framework CoreGraphics
// What do the display configuration calls answer? Changes only last for this program.
#include <CoreGraphics/CoreGraphics.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("G: %s = %ld\n", what, (long)(expr)); else printf("G: %s = signal %d\n", what, s_); } while (0)

static void changed(CGDirectDisplayID d, CGDisplayChangeSummaryFlags f, void *u) { printf("G: callback display %s, flags 0x%x\n", d == CGMainDisplayID() ? "main" : "other", f); }
static void show(const char *w, CGDirectDisplayID d)
{
	CGRect b = CGDisplayBounds(d); CGDisplayModeRef m = CGDisplayCopyDisplayMode(d);
	printf("G: %s: bounds %g,%g %gx%g, mode id %d, %zux%zu, pixels %zux%zu, %g Hz\n", w, b.origin.x, b.origin.y, b.size.width, b.size.height, m ? CGDisplayModeGetIODisplayModeID(m) : -1,
		m ? CGDisplayModeGetWidth(m) : 0, m ? CGDisplayModeGetHeight(m) : 0, m ? CGDisplayModeGetPixelWidth(m) : 0, m ? CGDisplayModeGetPixelHeight(m) : 0, m ? CGDisplayModeGetRefreshRate(m) : 0);
	if (m) CGDisplayModeRelease(m);
}
static void pump(void) { CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.7, false); }

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0); signal(SIGSEGV, fault); signal(SIGBUS, fault); signal(SIGABRT, fault); signal(SIGTRAP, fault); signal(SIGILL, fault);
	CGDirectDisplayID d = CGMainDisplayID(), ids[8], bad = 0x7fffff01; uint32_t n = 0;
	printf("G: online list = %d, count %u\n", CGGetOnlineDisplayList(8, ids, &n), n);
	show("start", d);
	printf("G: primary of main is main = %d, of unknown = 0x%x, of 0 = 0x%x\n", CGDisplayPrimaryDisplay(d) == d, CGDisplayPrimaryDisplay(bad), CGDisplayPrimaryDisplay(0));
	printf("G: main: always mirror %d, hw mirror %d, mirror %d, stereo %d\n", CGDisplayIsAlwaysInMirrorSet(d), CGDisplayIsInHWMirrorSet(d), CGDisplayIsInMirrorSet(d), CGDisplayIsStereo(d));
	printf("G: unknown: always mirror %d, hw mirror %d, mirror %d, stereo %d\n", CGDisplayIsAlwaysInMirrorSet(bad), CGDisplayIsInHWMirrorSet(bad), CGDisplayIsInMirrorSet(bad), CGDisplayIsStereo(bad));
	CFArrayRef modes = CGDisplayCopyAllDisplayModes(d, NULL); CFIndex count = modes ? CFArrayGetCount(modes) : 0; CGDisplayModeRef other = NULL, now = CGDisplayCopyDisplayMode(d);
	printf("G: modes = %ld\n", (long)count);
	for (CFIndex i = 0; i < count; i++) {
		CGDisplayModeRef m = (CGDisplayModeRef)CFArrayGetValueAtIndex(modes, i);
		if (i < 12) printf("G: mode %ld: id %d, %zux%zu, %g Hz, flags 0x%x\n", (long)i, CGDisplayModeGetIODisplayModeID(m), CGDisplayModeGetWidth(m), CGDisplayModeGetHeight(m), CGDisplayModeGetRefreshRate(m), CGDisplayModeGetIOFlags(m));
		if (!other && (CGDisplayModeGetWidth(m) != CGDisplayModeGetWidth(now) || CGDisplayModeGetHeight(m) != CGDisplayModeGetHeight(now))) other = m;
	}
	printf("G: mode type is CFGetTypeID = %d\n", now ? CGDisplayModeGetTypeID() == CFGetTypeID(now) : -1);
	CGDisplayRegisterReconfigurationCallback(changed, NULL);

	CGDisplayConfigRef c = NULL;
	printf("G: begin = %d, config set %d\n", CGBeginDisplayConfiguration(&c), c != NULL);
	printf("G: complete an empty one = %d\n", CGCompleteDisplayConfiguration(c, kCGConfigureForAppOnly)); pump();
	c = NULL; CGBeginDisplayConfiguration(&c); printf("G: cancel = %d\n", CGCancelDisplayConfiguration(c));
	CGDisplayConfigRef c2 = NULL; c = NULL;
	printf("G: two at once = %d, %d, different %d\n", CGBeginDisplayConfiguration(&c), CGBeginDisplayConfiguration(&c2), c != c2);
	printf("G: cancel both = %d, %d\n", CGCancelDisplayConfiguration(c), CGCancelDisplayConfiguration(c2));

	if (other) {
		c = NULL; CGBeginDisplayConfiguration(&c);
		printf("G: configure other mode = %d\n", CGConfigureDisplayWithDisplayMode(c, d, other, NULL)); show("before cancel", d);
		printf("G: cancel = %d\n", CGCancelDisplayConfiguration(c)); pump(); show("after cancel", d);
		c = NULL; CGBeginDisplayConfiguration(&c); CGConfigureDisplayWithDisplayMode(c, d, other, NULL); show("before complete", d);
		printf("G: complete = %d\n", CGCompleteDisplayConfiguration(c, kCGConfigureForAppOnly)); show("after complete", d); pump(); show("later", d);
		c = NULL; CGBeginDisplayConfiguration(&c); CGConfigureDisplayWithDisplayMode(c, d, now, NULL); printf("G: complete back = %d\n", CGCompleteDisplayConfiguration(c, kCGConfigureForAppOnly)); pump(); show("back", d);
	}
	c = NULL; CGBeginDisplayConfiguration(&c);
	printf("G: configure unknown display = %d\n", CGConfigureDisplayWithDisplayMode(c, bad, now, NULL));
	printf("G: configure NULL mode = %d\n", CGConfigureDisplayWithDisplayMode(c, d, NULL, NULL));
	printf("G: origin of main to 0,0 = %d\n", CGConfigureDisplayOrigin(c, d, 0, 0));
	printf("G: origin of main to 100,50 = %d\n", CGConfigureDisplayOrigin(c, d, 100, 50));
	printf("G: origin of unknown = %d\n", CGConfigureDisplayOrigin(c, bad, 0, 0));
	printf("G: mirror main of nothing = %d\n", CGConfigureDisplayMirrorOfDisplay(c, d, kCGNullDirectDisplay));
	printf("G: mirror main of main = %d\n", CGConfigureDisplayMirrorOfDisplay(c, d, d));
	printf("G: mirror main of unknown = %d\n", CGConfigureDisplayMirrorOfDisplay(c, d, bad));
	printf("G: mirror unknown of main = %d\n", CGConfigureDisplayMirrorOfDisplay(c, bad, d));
	printf("G: fade = %d\n", CGConfigureDisplayFadeEffect(c, 0.1f, 0.1f, 0, 0, 0));
	printf("G: fade negative = %d\n", CGConfigureDisplayFadeEffect(c, -1, 0.1f, 0, 0, 0));
	printf("G: stereo off = %d, on = %d\n", CGConfigureDisplayStereoOperation(c, d, 0, 0), CGConfigureDisplayStereoOperation(c, d, 1, 0));
	printf("G: cancel = %d\n", CGCancelDisplayConfiguration(c));
	c = NULL; CGBeginDisplayConfiguration(&c); CGConfigureDisplayOrigin(c, d, 100, 50); printf("G: complete with main at 100,50 = %d\n", CGCompleteDisplayConfiguration(c, kCGConfigureForAppOnly)); pump(); show("after the move", d);
	c = NULL; CGBeginDisplayConfiguration(&c); printf("G: complete with option 7 = %d\n", CGCompleteDisplayConfiguration(c, 7));

	SAFE("begin NULL", CGBeginDisplayConfiguration(NULL));
	SAFE("complete NULL", CGCompleteDisplayConfiguration(NULL, kCGConfigureForAppOnly));
	SAFE("cancel NULL", CGCancelDisplayConfiguration(NULL));
	SAFE("configure on NULL config", CGConfigureDisplayWithDisplayMode(NULL, d, now, NULL));
	SAFE("origin on NULL config", CGConfigureDisplayOrigin(NULL, d, 0, 0));
	SAFE("mirror on NULL config", CGConfigureDisplayMirrorOfDisplay(NULL, d, kCGNullDirectDisplay));
	SAFE("fade on NULL config", CGConfigureDisplayFadeEffect(NULL, 0.1f, 0.1f, 0, 0, 0));
	SAFE("mode id of NULL", CGDisplayModeGetIODisplayModeID(NULL));
	c = NULL; CGBeginDisplayConfiguration(&c); CGCancelDisplayConfiguration(c); SAFE("cancel twice", CGCancelDisplayConfiguration(c));
	printf("G: end\n"); return 0;
}
