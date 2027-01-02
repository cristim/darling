#!/bin/sh
# Regression test for HIToolbox/src/MenuTracking.m bitmap-backed popup menus
# when _CGSNativeDisplay(connection) == NULL (e.g. macOS.backend).
# Usage: sh tests/hitoolbox_menu_bitmap_popup.sh [path/to/MenuTracking.m]
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
SRC="${1:-$ROOT/src/frameworks/Carbon/HIToolbox/src/MenuTracking.m}"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/hitoolbox-menu-popup.XXXXXX")
trap 'rm -rf -- "$WORK"' EXIT

mkdir -p "$WORK/inc/HIToolbox" "$WORK/inc/CoreGraphics" "$WORK/inc/OpenGL"

cat > "$WORK/inc/HIToolbox/Menus.h" <<'EOF'
#pragma once
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <MacTypes.h>
#include <stdbool.h>
#include <stdint.h>
typedef struct OpaqueEventRef* EventRef;
typedef double EventTime;
enum { kEventAttributeNone = 0, kEventPriorityHigh = 2 };
EOF

cat > "$WORK/inc/HIToolbox/HIToolboxPrivate.h" <<'EOF'
#pragma once
#include <HIToolbox/Menus.h>
static inline bool _HIClassicScreenOn(void) { return false; }
static inline void _HIClassicScreenRestoreBits(void* p) { (void) p; }
static inline void* _HIClassicScreenSaveBits(const Rect* r) { (void) r; return NULL; }
static inline void _HIClassicScreenSetMenuBar(const void* p, size_t w, size_t h, size_t rb) { (void) p; (void) w; (void) h; (void) rb; }
static inline void _HIClassicScreenPutImage(const Rect* r, const void* p, size_t rb, bool c) { (void) r; (void) p; (void) rb; (void) c; }
static inline void _HIClassicScreenInvalidate(const Rect* r) { (void) r; }
CGPoint _HIClassicHostOffset(void);
EOF

cat > "$WORK/inc/CoreGraphics/CoreGraphicsPrivate.h" <<'EOF'
#pragma once
#include <CoreGraphics/CoreGraphics.h>
#include <stdbool.h>
#include <stdint.h>
typedef uint32_t CGSConnectionID, CGSWindowID, CGSSurfaceID;
typedef void* CGSRegionRef;
typedef enum { kCGSOrderOut = 0, kCGSOrderIn = 1 } CGSWindowOrderingMode;
enum {
	kCGSWindowStyleFloating = 1 << 0,
	kCGSWindowStyleUtility = 1 << 1,
	kCGSWindowStyleBorderless = 1 << 2,
	kCGSWindowStyleIgnoresMouse = 1 << 3,
	kCGSWindowStyleTransparent = 1 << 4,
	kCGSWindowStyleFixedSize = 1 << 5,
	kCGSWindowStyleNoFocus = 1 << 6,
	kCGSWindowStyleNoClose = 1 << 7,
	kCGSWindowStyleUnmanaged = 1 << 8,
};
typedef enum { CGSNativeConnectionKindX11 = 1, CGSNativeConnectionKindWayland = 2 } CGSNativeConnectionKind;
typedef struct { int kind; } CGSToplevelEvent;
CGSConnectionID CGSMainConnectionID(void);
void* _CGSNativeDisplay(CGSConnectionID cid);
CGSNativeConnectionKind _CGSNativeConnectionKind(void);
CGError CGSNewRegionWithRect(const CGRect* rect, CGSRegionRef* outRegion);
void CGSRegionRelease(CGSRegionRef region);
CGError CGSNewWindow(CGSConnectionID cid, int type, float x, float y, CGSRegionRef region, CGSWindowID* outWid);
CGError CGSSetWindowLevel(CGSConnectionID cid, CGSWindowID wid, CGWindowLevel level);
CGError _CGSWindowSetStyle(CGSConnectionID cid, CGSWindowID wid, uint32_t style);
CGError CGSSetWindowTitle(CGSConnectionID cid, CGSWindowID wid, CFStringRef title);
OSStatus CGSOrderWindow(CGSConnectionID cid, CGSWindowID wid, CGSWindowOrderingMode place, CGSWindowID rel);
CGError CGSReleaseWindow(CGSConnectionID cid, CGSWindowID wid);
CGError CGSAddSurface(CGSConnectionID cid, CGSWindowID wid, CGSSurfaceID* outSid);
CGError CGSSetSurfaceBounds(CGSConnectionID cid, CGSWindowID wid, CGSSurfaceID sid, CGRect bounds);
void* _CGSNativeWindowForSurfaceID(CGSConnectionID cid, CGSWindowID wid, CGSSurfaceID sid);
CGError _CGSCreateDisplayOverlayWindowWithStyle(CGSConnectionID cid, CGRect frame, uint32_t style, CGSWindowID* outWid, void** outNative);
CGError _CGSWindowDrawImage(CGSConnectionID cid, CGSWindowID wid, CGImageRef image, CGPoint origin);
EOF

cat > "$WORK/inc/CoreGraphics/CGSConnection.h" <<'EOF'
#pragma once
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphicsPrivate.h>
@class CGSWindow;
@interface CGSConnection : NSObject
- (CGSWindow*)windowForId:(CGSWindowID)wid;
@end
CGSConnection* _CGSConnectionForID(CGSConnectionID cid);
EOF

cat > "$WORK/inc/CoreGraphics/CGSWindow.h" <<'EOF'
#pragma once
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphicsPrivate.h>
@interface CGSWindow : NSObject
- (void)setToplevelEventProc:(void (*)(CGSWindow*, const CGSToplevelEvent*, void*))proc info:(void*)info;
- (CGError)setToplevelHoldsInputForMenu:(BOOL)holds;
@end
EOF

cat > "$WORK/inc/OpenGL/OpenGL.h" <<'EOF'
#pragma once
#include <stdint.h>
typedef void* CGLWindowRef;
typedef void* CGLContextObj;
typedef int CGLError, GLsizei;
typedef uint32_t GLuint;
enum {
	kCGLNoError = 0, GL_TEXTURE_2D = 1, GL_PROJECTION = 2, GL_MODELVIEW = 3, GL_BLEND = 4,
	GL_DEPTH_TEST = 5, GL_UNPACK_ALIGNMENT = 6, GL_TEXTURE_MIN_FILTER = 7, GL_TEXTURE_MAG_FILTER = 8,
	GL_NEAREST = 9, GL_RGBA = 10, GL_BGRA = 11, GL_UNSIGNED_BYTE = 12, GL_BACK = 13,
	GL_COLOR_BUFFER_BIT = 14, GL_QUADS = 15,
};
void CGLRegisterNativeDisplay(void* dpy);
void CGLRegisterNativeDisplayForPlatform(void* dpy, int platform);
CGLWindowRef CGLGetWindow(void* native);
CGLError CGLCreateContextForWindow(CGLWindowRef w, CGLContextObj* ctx);
CGLContextObj CGLGetCurrentContext(void);
CGLError CGLSetCurrentContext(CGLContextObj ctx);
CGLError CGLReleaseContext(CGLContextObj ctx);
void CGLDestroyWindow(CGLWindowRef w);
CGLError CGLContextMakeCurrentAndAttachToWindow(CGLContextObj ctx, CGLWindowRef w);
CGLError CGLFlushDrawable(CGLContextObj ctx);
void glDeleteTextures(GLsizei n, const GLuint* t);
void glGenTextures(GLsizei n, GLuint* t);
void glViewport(int x, int y, GLsizei w, GLsizei h);
void glMatrixMode(int m);
void glLoadIdentity(void);
void glOrtho(double l, double r, double b, double t, double n, double f);
void glDisable(int cap);
void glEnable(int cap);
void glBindTexture(int target, GLuint tex);
void glPixelStorei(int p, int v);
void glTexParameteri(int target, int p, int v);
void glTexImage2D(int target, int lvl, int ifmt, GLsizei w, GLsizei h, int border, int fmt, int type, const void* px);
void glDrawBuffer(int buf);
void glClearColor(float r, float g, float b, float a);
void glClear(int mask);
void glColor4f(float r, float g, float b, float a);
void glBegin(int mode);
void glTexCoord2f(float s, float t);
void glVertex2f(float x, float y);
void glEnd(void);
EOF

python3 - "$SRC" "$WORK/test_menu_popup.m" <<'PY'
import sys
src = open(sys.argv[1]).read()
start = src.index("struct MenuWindow\n")
end = src.index("// ---------------------------------------------------------------------------------------\n// Layout and drawing")
slice_code = src[start:end]

harness = r"""
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreGraphics/CoreGraphicsPrivate.h>
#import <CoreGraphics/CGSConnection.h>
#import <CoreGraphics/CGSWindow.h>
#include <OpenGL/OpenGL.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/HIToolboxPrivate.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

@implementation CGSWindow
- (void)setToplevelEventProc:(void (*)(CGSWindow*, const CGSToplevelEvent*, void*))p info:(void*)i { (void) p; (void) i; }
- (CGError)setToplevelHoldsInputForMenu:(BOOL)h { (void) h; return kCGErrorSuccess; }
@end
@implementation CGSConnection
- (CGSWindow*)windowForId:(CGSWindowID)w { (void) w; return nil; }
@end

static int g_failures;
#define CHECK(cond) do { if (!(cond)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static struct {
	CGSConnectionID cid, nextWid, releasedWid, lastDrawWid;
	void* nativeDisplay;
	CGPoint hostOffset;
	CGError regionErr, newWindowErr, setLevelErr, setStyleErr, orderInErr;
	int seq, setLevelSeq, setStyleSeq, orderInSeq;
	int regionCalls, regionReleases, newWindowCalls, setLevelCalls, setStyleCalls;
	int orderInCalls, orderOutCalls, releaseCalls, titleCalls, drawImageCalls, cglCalls;
	CGRect lastRegionRect;
	CGWindowLevel lastLevel;
	uint32_t lastStyle;
	CGPoint lastDrawOrigin;
	size_t lastDrawWidth, lastDrawHeight;
	uint8_t topPx[4], botPx[4];
} g_state;

static void resetState(void) { memset(&g_state, 0, sizeof(g_state)); g_state.cid = 1; g_state.nextWid = 42; }

CGPoint _HIClassicHostOffset(void) { return g_state.hostOffset; }
CGSConnectionID CGSMainConnectionID(void) { return g_state.cid; }
void* _CGSNativeDisplay(CGSConnectionID cid) { (void) cid; return g_state.nativeDisplay; }
CGSNativeConnectionKind _CGSNativeConnectionKind(void) { return CGSNativeConnectionKindWayland; }
CGSConnection* _CGSConnectionForID(CGSConnectionID cid) { (void) cid; return nil; }
CGError CGSNewRegionWithRect(const CGRect* r, CGSRegionRef* out) {
	g_state.regionCalls++; g_state.lastRegionRect = *r;
	if (g_state.regionErr != kCGErrorSuccess) return g_state.regionErr;
	*out = (CGSRegionRef) 0x1; return kCGErrorSuccess;
}
void CGSRegionRelease(CGSRegionRef r) { (void) r; g_state.regionReleases++; }
CGError CGSNewWindow(CGSConnectionID c, int t, float x, float y, CGSRegionRef r, CGSWindowID* out) {
	(void) c; (void) t; (void) x; (void) y; (void) r; g_state.newWindowCalls++;
	if (g_state.newWindowErr != kCGErrorSuccess) return g_state.newWindowErr;
	*out = g_state.nextWid++; return kCGErrorSuccess;
}
CGError CGSSetWindowLevel(CGSConnectionID c, CGSWindowID w, CGWindowLevel l) {
	(void) c; (void) w; g_state.setLevelCalls++; g_state.setLevelSeq = ++g_state.seq;
	g_state.lastLevel = l; return g_state.setLevelErr;
}
CGError _CGSWindowSetStyle(CGSConnectionID c, CGSWindowID w, uint32_t s) {
	(void) c; (void) w; g_state.setStyleCalls++; g_state.setStyleSeq = ++g_state.seq;
	g_state.lastStyle = s; return g_state.setStyleErr;
}
CGError CGSSetWindowTitle(CGSConnectionID c, CGSWindowID w, CFStringRef t) { (void) c; (void) w; (void) t; g_state.titleCalls++; return kCGErrorSuccess; }
OSStatus CGSOrderWindow(CGSConnectionID c, CGSWindowID w, CGSWindowOrderingMode p, CGSWindowID rel) {
	(void) c; (void) w; (void) rel;
	if (p == kCGSOrderIn) { g_state.orderInCalls++; g_state.orderInSeq = ++g_state.seq; return g_state.orderInErr; }
	g_state.orderOutCalls++; return kCGErrorSuccess;
}
CGError CGSReleaseWindow(CGSConnectionID c, CGSWindowID w) { (void) c; g_state.releaseCalls++; g_state.releasedWid = w; return kCGErrorSuccess; }
CGError CGSAddSurface(CGSConnectionID c, CGSWindowID w, CGSSurfaceID* s) { (void) c; (void) w; (void) s; g_state.cglCalls++; return kCGErrorFailure; }
CGError CGSSetSurfaceBounds(CGSConnectionID c, CGSWindowID w, CGSSurfaceID s, CGRect b) { (void) c; (void) w; (void) s; (void) b; g_state.cglCalls++; return kCGErrorFailure; }
void* _CGSNativeWindowForSurfaceID(CGSConnectionID c, CGSWindowID w, CGSSurfaceID s) { (void) c; (void) w; (void) s; g_state.cglCalls++; return NULL; }
CGError _CGSCreateDisplayOverlayWindowWithStyle(CGSConnectionID c, CGRect f, uint32_t s, CGSWindowID* w, void** n) { (void) c; (void) f; (void) s; (void) w; (void) n; g_state.cglCalls++; return kCGErrorFailure; }

CGError _CGSWindowDrawImage(CGSConnectionID c, CGSWindowID wid, CGImageRef img, CGPoint origin) {
	(void) c; g_state.drawImageCalls++; g_state.lastDrawWid = wid; g_state.lastDrawOrigin = origin;
	g_state.lastDrawWidth = CGImageGetWidth(img); g_state.lastDrawHeight = CGImageGetHeight(img);
	CFDataRef data = CGDataProviderCopyData(CGImageGetDataProvider(img));
	if (data && g_state.lastDrawWidth > 0 && g_state.lastDrawHeight > 1) {
		const uint8_t* b = CFDataGetBytePtr(data);
		size_t rb = CGImageGetBytesPerRow(img);
		memcpy(g_state.topPx, b + (g_state.lastDrawWidth / 2) * 4, 4);
		memcpy(g_state.botPx, b + (g_state.lastDrawHeight - 2) * rb + (g_state.lastDrawWidth / 2) * 4, 4);
		CFRelease(data);
	} else if (data) CFRelease(data);
	return kCGErrorSuccess;
}

void CGLRegisterNativeDisplay(void* d) { (void) d; g_state.cglCalls++; }
void CGLRegisterNativeDisplayForPlatform(void* d, int p) { (void) d; (void) p; g_state.cglCalls++; }
CGLWindowRef CGLGetWindow(void* n) { (void) n; g_state.cglCalls++; return NULL; }
CGLError CGLCreateContextForWindow(CGLWindowRef w, CGLContextObj* c) { (void) w; (void) c; g_state.cglCalls++; return -1; }
CGLContextObj CGLGetCurrentContext(void) { g_state.cglCalls++; return NULL; }
CGLError CGLSetCurrentContext(CGLContextObj c) { (void) c; g_state.cglCalls++; return -1; }
CGLError CGLReleaseContext(CGLContextObj c) { (void) c; g_state.cglCalls++; return -1; }
void CGLDestroyWindow(CGLWindowRef w) { (void) w; g_state.cglCalls++; }
CGLError CGLContextMakeCurrentAndAttachToWindow(CGLContextObj c, CGLWindowRef w) { (void) c; (void) w; g_state.cglCalls++; return -1; }
CGLError CGLFlushDrawable(CGLContextObj c) { (void) c; g_state.cglCalls++; return -1; }
void glDeleteTextures(GLsizei n, const GLuint* t) { (void) n; (void) t; g_state.cglCalls++; }
void glGenTextures(GLsizei n, GLuint* t) { (void) n; (void) t; g_state.cglCalls++; }
void glViewport(int x, int y, GLsizei w, GLsizei h) { (void) x; (void) y; (void) w; (void) h; g_state.cglCalls++; }
void glMatrixMode(int m) { (void) m; g_state.cglCalls++; }
void glLoadIdentity(void) { g_state.cglCalls++; }
void glOrtho(double l, double r, double b, double t, double n, double f) { (void) l; (void) r; (void) b; (void) t; (void) n; (void) f; g_state.cglCalls++; }
void glDisable(int cap) { (void) cap; g_state.cglCalls++; }
void glEnable(int cap) { (void) cap; g_state.cglCalls++; }
void glBindTexture(int t, GLuint tx) { (void) t; (void) tx; g_state.cglCalls++; }
void glPixelStorei(int p, int v) { (void) p; (void) v; g_state.cglCalls++; }
void glTexParameteri(int t, int p, int v) { (void) t; (void) p; (void) v; g_state.cglCalls++; }
void glTexImage2D(int t, int l, int i, GLsizei w, GLsizei h, int b, int f, int ty, const void* px) { (void) t; (void) l; (void) i; (void) w; (void) h; (void) b; (void) f; (void) ty; (void) px; g_state.cglCalls++; }
void glDrawBuffer(int buf) { (void) buf; g_state.cglCalls++; }
void glClearColor(float r, float g, float b, float a) { (void) r; (void) g; (void) b; (void) a; g_state.cglCalls++; }
void glClear(int mask) { (void) mask; g_state.cglCalls++; }
void glColor4f(float r, float g, float b, float a) { (void) r; (void) g; (void) b; (void) a; g_state.cglCalls++; }
void glBegin(int mode) { (void) mode; g_state.cglCalls++; }
void glTexCoord2f(float s, float t) { (void) s; (void) t; g_state.cglCalls++; }
void glVertex2f(float x, float y) { (void) x; (void) y; g_state.cglCalls++; }
void glEnd(void) { g_state.cglCalls++; }
static void menuDismissed(CGSWindow* w, const CGSToplevelEvent* e, void* i) { (void) w; (void) e; (void) i; }
""" + slice_code + r"""
int main(void) {
	const uint32_t expectedBarStyle = kCGSWindowStyleBorderless | kCGSWindowStyleNoFocus | kCGSWindowStyleUtility;
	const uint32_t expectedPopupStyle = kCGSWindowStyleUnmanaged | expectedBarStyle;
	CGRect frame = CGRectMake(24, 32, 120, 48);

	resetState(); g_state.hostOffset = CGPointMake(10, 20);
	struct MenuWindow* win = createMenuWindow(frame, kCGPopUpMenuWindowLevel);
	CHECK(win != NULL);
	if (win) {
		CHECK(CGRectEqualToRect(win->frame, frame));
		CHECK(g_state.regionCalls == 1 && g_state.regionReleases == 1 && CGRectEqualToRect(g_state.lastRegionRect, CGRectMake(34, 52, 120, 48)));
		CHECK(g_state.newWindowCalls == 1 && g_state.setLevelCalls == 1 && g_state.lastLevel == kCGPopUpMenuWindowLevel);
		CHECK(g_state.setStyleCalls == 1 && g_state.lastStyle == expectedPopupStyle);
		CHECK(g_state.setLevelSeq < g_state.orderInSeq && g_state.setStyleSeq < g_state.orderInSeq);
		CHECK(g_state.titleCalls == 1 && g_state.orderInCalls == 1 && g_state.cglCalls == 0);
		CHECK(win->gl == NULL && win->glWindow == NULL && win->bitmap != NULL && win->pixels != NULL);
		CGContextSetRGBFillColor(win->bitmap, 1.0, 0.0, 0.0, 1.0);
		CGContextFillRect(win->bitmap, CGRectMake(0, 0, 120, 24));
		CGContextSetRGBFillColor(win->bitmap, 0.0, 0.0, 1.0, 1.0);
		CGContextFillRect(win->bitmap, CGRectMake(0, 24, 120, 24));
		presentMenuWindow(win);
		CHECK(g_state.drawImageCalls == 1 && g_state.lastDrawWid == 42 && CGPointEqualToPoint(g_state.lastDrawOrigin, CGPointZero));
		CHECK(g_state.lastDrawWidth == 120 && g_state.lastDrawHeight == 48 && g_state.cglCalls == 0);
		CHECK(g_state.topPx[0] == 0 && g_state.topPx[1] == 0 && g_state.topPx[2] == 255 && g_state.topPx[3] == 255);
		CHECK(g_state.botPx[0] == 255 && g_state.botPx[1] == 0 && g_state.botPx[2] == 0 && g_state.botPx[3] == 255);
		destroyMenuWindow(win);
		CHECK(g_state.orderOutCalls == 1 && g_state.releaseCalls == 1 && g_state.releasedWid == 42 && g_state.cglCalls == 0);
	}
	resetState(); g_state.cid = 0;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.newWindowCalls == 0 && g_state.cglCalls == 0);
	resetState();
	CHECK(createMenuWindow(CGRectMake(0, 0, 0, 48), kCGPopUpMenuWindowLevel) == NULL);
	CHECK(createMenuWindow(CGRectMake(0, 0, 120, -10), kCGPopUpMenuWindowLevel) == NULL);
	CHECK(createMenuWindow(CGRectMake(0, 0, NAN, 48), kCGPopUpMenuWindowLevel) == NULL);
	CHECK(createMenuWindow(CGRectMake(0, 0, INFINITY, 48), kCGPopUpMenuWindowLevel) == NULL);
	CHECK(createMenuWindow(CGRectMake(0, 0, 70000, 48), kCGPopUpMenuWindowLevel) == NULL);
	CHECK(g_state.newWindowCalls == 0 && g_state.regionCalls == 0);
	resetState(); g_state.regionErr = kCGErrorFailure;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.newWindowCalls == 0 && g_state.releaseCalls == 0);
	resetState(); g_state.newWindowErr = kCGErrorFailure;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.regionReleases == 1 && g_state.releaseCalls == 0 && g_state.orderInCalls == 0);
	resetState(); g_state.nextWid = 0;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.setLevelCalls == 0 && g_state.setStyleCalls == 0 && g_state.releaseCalls == 0 && g_state.orderInCalls == 0);
	resetState(); g_state.setLevelErr = kCGErrorFailure;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.setStyleCalls == 0 && g_state.orderInCalls == 0 && g_state.orderOutCalls == 1 && g_state.releaseCalls == 1 && g_state.releasedWid == 42);
	resetState(); g_state.setStyleErr = kCGErrorFailure;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.orderOutCalls == 1 && g_state.releaseCalls == 1 && g_state.releasedWid == 42 && g_state.orderInCalls == 0);
	resetState(); g_state.orderInErr = kCGErrorFailure;
	CHECK(createMenuWindow(frame, kCGPopUpMenuWindowLevel) == NULL && g_state.orderOutCalls == 1 && g_state.releaseCalls == 1 && g_state.releasedWid == 42);
	resetState();
	win = createMenuWindow(CGRectMake(0, 0, 640.2, 21.4), kCGMainMenuWindowLevel);
	CHECK(win != NULL);
	if (win) {
		CHECK(g_state.lastLevel == kCGMainMenuWindowLevel && g_state.lastStyle == expectedBarStyle);
		CHECK(CGRectEqualToRect(g_state.lastRegionRect, CGRectMake(0, 0, 641, 22)));
		destroyMenuWindow(win);
	}
	resetState();
	win = createMenuWindow(frame, kCGPopUpMenuWindowLevel + 1);
	CHECK(win != NULL && g_state.lastStyle == expectedBarStyle);
	if (win) destroyMenuWindow(win);
	if (g_failures) { fprintf(stderr, "FAIL (%d failures)\n", g_failures); return 1; }
	printf("PASS\n");
	return 0;
}
"""
open(sys.argv[2], "w").write(harness)
PY

clang -Wall -Wextra -Wno-unused-function -Wno-unused-variable -I"$WORK/inc" \
	"$WORK/test_menu_popup.m" -framework CoreGraphics -framework CoreFoundation -framework Foundation \
	-o "$WORK/test_menu_popup"
"$WORK/test_menu_popup"
