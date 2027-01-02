/* SPDX-License-Identifier: GPL-3.0-only */
/* DARLING_HOST_GL CGL window/surface bridge (cgs_macos_surface), parameters, offscreen, and misc CGL entry points. */
#include "dh_host_gl.h"
#include <CoreFoundation/CFNotificationCenter.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>

struct dh_cgl_window *dh_cgl_window_retain(struct dh_cgl_window *w)
{
	if (w) atomic_fetch_add(&w->refs, 1);
	return w;
}

void dh_cgl_window_release(struct dh_cgl_window *w)
{
	if (!w || atomic_fetch_sub(&w->refs, 1) != 1) return;
	free(w->last_bgra);
	pthread_mutex_destroy(&w->lock);
	free(w);
}

void dh_gl_resize_if_needed(CGLContextObj ctx, uint32_t w, uint32_t h)
{
	if (!w || !h || w > DH_GL_MAX_DIM || h > DH_GL_MAX_DIM || (w == ctx->width && h == ctx->height)) return;
	(void)dh_gl_cmd_flush(ctx);
	if (dh_gl_resize(ctx->dh_conn, ctx->dh_ctx, w, h) == DH_OK) { ctx->width = w; ctx->height = h; }
}

static void sync_window_surface(CGLContextObj ctx, struct dh_cgl_window *w)
{
	if (!w) return;
	pthread_mutex_lock(&w->lock);
	cgs_macos_surface *s = w->destroyed ? NULL : w->surface;
	uint32_t gen = s ? __atomic_load_n(&s->generation, __ATOMIC_ACQUIRE) : 0;
	uint32_t sw = s ? __atomic_load_n(&s->width_px, __ATOMIC_ACQUIRE) : 0;
	uint32_t sh = s ? __atomic_load_n(&s->height_px, __ATOMIC_ACQUIRE) : 0;
	int need = s && (gen != w->last_gen || sw != ctx->width || sh != ctx->height);
	if (need) { w->last_gen = gen; w->width = sw; w->height = sh; }
	pthread_mutex_unlock(&w->lock);
	if (need && sw && sh) dh_gl_resize_if_needed(ctx, sw, sh);
}

CGLError CGLUpdateContext(CGLContextObj ctx)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	sync_window_surface(ctx, ctx->window);
	pthread_mutex_unlock(&ctx->lock);
	return kCGLNoError;
}

CGLError CGLFlushDrawable(CGLContextObj ctx)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	struct dh_cgl_window *w = dh_cgl_window_retain(ctx->window);
	sync_window_surface(ctx, w);
	(void)dh_gl_cmd_flush(ctx);
	if ((uint64_t)ctx->width * ctx->height > UINT32_MAX / 4u) {
		pthread_mutex_unlock(&ctx->lock);
		dh_cgl_window_release(w);
		return kCGLBadAlloc;
	}
	uint32_t need = ctx->width * ctx->height * 4u, ow = 0, oh = 0;
	if (ctx->swap_cap < need) {
		uint8_t *nb = realloc(ctx->swap_buf, need);
		if (!nb) { pthread_mutex_unlock(&ctx->lock); dh_cgl_window_release(w); return kCGLBadAlloc; }
		ctx->swap_buf = nb; ctx->swap_cap = need;
	}
	int32_t st = dh_gl_swap(ctx->dh_conn, ctx->dh_ctx, ctx->swap_buf, ctx->swap_cap, &ow, &oh);
	if (st == DH_E_TOO_BIG && ow && oh && (uint64_t)ow * oh <= UINT32_MAX / 4u) {
		need = ow * oh * 4u;
		uint8_t *nb = realloc(ctx->swap_buf, need);
		if (nb) {
			ctx->swap_buf = nb; ctx->swap_cap = need;
			st = dh_gl_swap(ctx->dh_conn, ctx->dh_ctx, ctx->swap_buf, ctx->swap_cap, &ow, &oh);
		}
	}
	if (st != DH_OK) { pthread_mutex_unlock(&ctx->lock); dh_cgl_window_release(w); return kCGLBadDrawable; }
	uint32_t bytes = ow * oh * 4u;
	if (ctx->offscreen_base && ctx->offscreen_w == ow && ctx->offscreen_h == oh &&
	    (uint64_t)(uint32_t)ctx->offscreen_rowbytes >= (uint64_t)ow * 4u) {
		for (uint32_t y = 0; y < oh; y++)
			memcpy((uint8_t *)ctx->offscreen_base + (size_t)y * (size_t)ctx->offscreen_rowbytes,
			       ctx->swap_buf + (size_t)y * ow * 4u, (size_t)ow * 4u);
	}
	uint32_t opaq = ctx->surface_opacity != 0 ? 1u : 0u;
	uint8_t *snap = NULL;
	int (*present_fn)(void *, const void *, uint32_t, uint32_t, uint32_t, uint32_t) = NULL;
	void *present_ctx = NULL;
	void *notify_obj = NULL;
	if (w) {
		pthread_mutex_lock(&w->lock);
		if (!w->destroyed) {
			if (w->last_cap < bytes) {
				uint8_t *nb = realloc(w->last_bgra, bytes);
				if (nb) { w->last_bgra = nb; w->last_cap = bytes; }
			}
			if (w->last_bgra && w->last_cap >= bytes) {
				memcpy(w->last_bgra, ctx->swap_buf, bytes);
				w->last_w = ow; w->last_h = oh; w->last_opaque = opaq;
			}
			notify_obj = w->native_window;
			if (w->surface && w->surface->present) {
				present_fn = w->surface->present;
				present_ctx = w->surface->ctx;
			}
		}
		pthread_mutex_unlock(&w->lock);
	}
	if (present_fn && bytes) {
		snap = malloc(bytes);
		if (snap) memcpy(snap, ctx->swap_buf, bytes);
	}
	/* Unlock ctx->lock before external present callback and CF notification to prevent deadlock/reentrancy UB. */
	pthread_mutex_unlock(&ctx->lock);
	if (present_fn && snap) {
		(void)present_fn(present_ctx, snap, ow, oh, ow * 4u, opaq);
		free(snap);
	}
	if (notify_obj)
		CFNotificationCenterPostNotification(CFNotificationCenterGetLocalCenter(), kCGLWindowDidSwapNotification, notify_obj, NULL, true);
	dh_cgl_window_release(w);
	return kCGLNoError;
}

CGLError CGLSetParameter(CGLContextObj ctx, CGLContextParameter p, const GLint *v)
{
	if (!ctx || !v) return ctx ? kCGLBadAddress : kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	CGLError e = kCGLNoError;
	if (p == kCGLCPSwapInterval) ctx->swap_interval = *v;
	else if (p == kCGLCPSurfaceOpacity) ctx->surface_opacity = *v ? 1 : 0;
	else e = kCGLBadProperty;
	pthread_mutex_unlock(&ctx->lock);
	return e;
}
CGLError CGLGetParameter(CGLContextObj ctx, CGLContextParameter p, GLint *v)
{
	if (!ctx || !v) return ctx ? kCGLBadAddress : kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	CGLError e = kCGLNoError;
	if (p == kCGLCPSwapInterval) *v = ctx->swap_interval;
	else if (p == kCGLCPSurfaceOpacity) *v = ctx->surface_opacity;
	else e = kCGLBadProperty;
	pthread_mutex_unlock(&ctx->lock);
	return e;
}
CGLError CGLSetOffScreen(CGLContextObj ctx, GLsizei w, GLsizei h, GLint rowbytes, void *base)
{
	if (!ctx || !base || w <= 0 || h <= 0 || (uint32_t)w > DH_GL_MAX_DIM || (uint32_t)h > DH_GL_MAX_DIM ||
	    rowbytes < 0 || (uint64_t)(uint32_t)rowbytes < (uint64_t)(uint32_t)w * 4u)
		return kCGLBadOffScreen;
	pthread_mutex_lock(&ctx->lock);
	dh_gl_resize_if_needed(ctx, (uint32_t)w, (uint32_t)h);
	ctx->offscreen_base = base; ctx->offscreen_w = (uint32_t)w; ctx->offscreen_h = (uint32_t)h; ctx->offscreen_rowbytes = rowbytes;
	pthread_mutex_unlock(&ctx->lock);
	return kCGLNoError;
}
CGLError CGLGetOffScreen(CGLContextObj ctx, GLsizei *w, GLsizei *h, GLint *rb, void **base)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	if (w) *w = (GLsizei)ctx->offscreen_w; if (h) *h = (GLsizei)ctx->offscreen_h;
	if (rb) *rb = ctx->offscreen_rowbytes; if (base) *base = ctx->offscreen_base;
	pthread_mutex_unlock(&ctx->lock);
	return kCGLNoError;
}
void CGLGetVersion(GLint *maj, GLint *min) { if (maj) *maj = 1; if (min) *min = 3; }
const char *CGLErrorString(CGLError e) { return e == kCGLNoError ? "no error" : "CGL error"; }
CGLError CGLEnable(CGLContextObj c, CGLContextEnable p) { (void)p; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLDisable(CGLContextObj c, CGLContextEnable p) { (void)p; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLIsEnabled(CGLContextObj c, CGLContextEnable p, GLint *en) { (void)p; if (!c || !en) return c ? kCGLBadAddress : kCGLBadContext; *en = 0; return kCGLNoError; }
CGLError CGLSetOption(CGLGlobalOption p, GLint v) { (void)p; (void)v; return kCGLNoError; }
CGLError CGLGetOption(CGLGlobalOption p, GLint *v) { (void)p; if (!v) return kCGLBadAddress; *v = 0; return kCGLNoError; }
CGLError CGLClearDrawable(CGLContextObj ctx)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	struct dh_cgl_window *old = ctx->window;
	ctx->window = NULL; ctx->offscreen_base = NULL;
	pthread_mutex_unlock(&ctx->lock);
	dh_cgl_window_release(old);
	return kCGLNoError;
}
CGLError CGLGetVirtualScreen(CGLContextObj c, GLint *s) { if (!c) return kCGLBadContext; if (!s) return kCGLBadAddress; *s = 0; return kCGLNoError; }
CGLError CGLSetVirtualScreen(CGLContextObj c, GLint s) { if (!c) return kCGLBadContext; return s == 0 ? kCGLNoError : kCGLBadValue; }
CGLError CGLSetFullScreen(CGLContextObj c) { (void)c; return kCGLBadFullScreen; }
CGLError CGLSetFullScreenOnDisplay(CGLContextObj c, GLuint m) { (void)c; (void)m; return kCGLBadFullScreen; }
CGLError _CGLSetFullScreenOnDisplay(CGLContextObj c, GLuint m) { return CGLSetFullScreenOnDisplay(c, m); }
CGLError _CGLSetViewport(CGLContextObj c, GLsizei w, GLsizei h) { if (!c) return kCGLBadContext; pthread_mutex_lock(&c->lock); dh_gl_resize_if_needed(c, (uint32_t)w, (uint32_t)h); pthread_mutex_unlock(&c->lock); return kCGLNoError; }
CGLError CGLSetDrawableRefreshRate(CGLContextObj c, uint32_t mhz) { (void)mhz; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLRegisterNativeDisplay(void *d) { (void)d; return kCGLNoError; }
CGLError CGLRegisterNativeDisplayForPlatform(void *d, unsigned int p) { (void)d; (void)p; return kCGLNoError; }
CGLError CGLSetSurface(CGLContextObj c, CGSConnectionID cid, CGSWindowID wid, CGSSurfaceID sid)
{
	if (!c) return kCGLBadContext;
	pthread_mutex_lock(&c->lock); c->cid = cid; c->wid = wid; c->sid = sid; pthread_mutex_unlock(&c->lock);
	return kCGLNoError;
}
CGLError CGLGetSurface(CGLContextObj c, CGSConnectionID *cid, CGSWindowID *wid, CGSSurfaceID *sid)
{
	if (!c) return kCGLBadContext;
	pthread_mutex_lock(&c->lock);
	if (cid) *cid = c->cid; if (wid) *wid = c->wid; if (sid) *sid = c->sid;
	pthread_mutex_unlock(&c->lock);
	return kCGLNoError;
}
int CGLAreContextsShared(CGLContextObj a, CGLContextObj b) { return a && b && a->share_group == b->share_group; }
CGLError CGLCopyContext(CGLContextObj s, CGLContextObj d, GLbitfield m) { (void)m; return (s && d) ? kCGLBadState : kCGLBadContext; }

static CGLWindowRef make_window(void *nw, cgs_macos_surface *surf)
{
	struct dh_cgl_window *w = calloc(1, sizeof *w);
	if (!w) return NULL;
	atomic_init(&w->refs, 1);
	pthread_mutex_init(&w->lock, NULL);
	w->native_window = nw;
	w->surface = surf;
	if (surf) {
		w->width = __atomic_load_n(&surf->width_px, __ATOMIC_ACQUIRE);
		w->height = __atomic_load_n(&surf->height_px, __ATOMIC_ACQUIRE);
		w->last_gen = __atomic_load_n(&surf->generation, __ATOMIC_ACQUIRE);
	}
	return (CGLWindowRef)w;
}

CGLWindowRef CGLGetWindowForMacOSSurface(CGLContextObj ctx, cgs_macos_surface *surf)
{
	(void)ctx;
	if (!surf || surf->magic != CGS_MACOS_SURFACE_MAGIC || surf->version != CGS_MACOS_SURFACE_VERSION) return NULL;
	return make_window(surf, surf);
}
CGLWindowRef CGLGetWindow(void *nw) { return CGLGetWindowForContext(NULL, nw); }
CGLWindowRef CGLGetWindowWithAlpha(void *nw, unsigned long vid) { (void)vid; return CGLGetWindowForContext(NULL, nw); }
CGLWindowRef CGLGetWindowForContext(CGLContextObj ctx, void *nw)
{
	(void)ctx;
	if (!nw) return NULL;
	cgs_macos_surface *surf = NULL;
	uintptr_t addr = (uintptr_t)nw;
	if (addr >= 0x10000u && (addr & (_Alignof(cgs_macos_surface) - 1u)) == 0) {
		cgs_macos_surface *cand = (cgs_macos_surface *)nw;
		if (cand->magic == CGS_MACOS_SURFACE_MAGIC && cand->version == CGS_MACOS_SURFACE_VERSION)
			surf = cand;
	}
	return make_window(nw, surf);
}
void CGLDestroyWindow(CGLWindowRef wr)
{
	struct dh_cgl_window *w = (struct dh_cgl_window *)wr;
	if (!w) return;
	pthread_mutex_lock(&w->lock);
	w->destroyed = 1; w->surface = NULL; w->native_window = NULL;
	pthread_mutex_unlock(&w->lock);
	dh_cgl_window_release(w);
}
CGLError CGLCreateContextForWindow(CGLWindowRef wr, CGLContextObj *out)
{
	(void)wr;
	CGLPixelFormatAttribute a[] = { kCGLPFADoubleBuffer, 0 };
	CGLPixelFormatObj pf = NULL;
	CGLError e = CGLChoosePixelFormat(a, &pf, NULL);
	if (e != kCGLNoError) return e;
	e = CGLCreateContext(pf, NULL, out);
	CGLReleasePixelFormat(pf);
	return e;
}
CGLError CGLContextMakeCurrentAndAttachToWindow(CGLContextObj ctx, CGLWindowRef wr)
{
	if (!ctx || !wr) return ctx ? kCGLBadWindow : kCGLBadContext;
	struct dh_cgl_window *w = dh_cgl_window_retain((struct dh_cgl_window *)wr);
	pthread_mutex_lock(&ctx->lock);
	struct dh_cgl_window *old = ctx->window;
	ctx->window = w;
	sync_window_surface(ctx, w);
	pthread_mutex_unlock(&ctx->lock);
	dh_cgl_window_release(old);
	return CGLSetCurrentContext(ctx);
}
int CGLCopyWindowLastSwapBGRA(CGLWindowRef wr, void *dst, uint32_t dst_bytes, uint32_t *out_w, uint32_t *out_h, uint32_t *out_opaque)
{
	struct dh_cgl_window *w = (struct dh_cgl_window *)wr;
	if (!w) return DH_E_INVAL;
	pthread_mutex_lock(&w->lock);
	uint32_t bytes = w->last_w * w->last_h * 4u;
	if (out_w) *out_w = w->last_w; if (out_h) *out_h = w->last_h; if (out_opaque) *out_opaque = w->last_opaque;
	if (!w->last_bgra || bytes == 0) { pthread_mutex_unlock(&w->lock); return DH_E_TIMEOUT; }
	if (!dst || dst_bytes < bytes) { pthread_mutex_unlock(&w->lock); return DH_E_TOO_BIG; }
	memcpy(dst, w->last_bgra, bytes);
	pthread_mutex_unlock(&w->lock);
	return DH_OK;
}
